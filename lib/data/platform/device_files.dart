import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// A file the user picked.
final class PickedFile {
  const PickedFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// The picked file is bigger than the caller accepts (it is not read).
final class FileTooLargeException implements Exception {
  const FileTooLargeException();
}

/// Files outside the database: sharing a file through the system share
/// sheet, picking one, and the safety copy kept before a restore (spec §10).
abstract interface class DeviceFiles {
  /// The installed app's version ("1.0.0+1").
  Future<String> appVersion();

  /// Saves [bytes] as a temporary [fileName] and opens the share sheet.
  /// Returns whether the user chose where it goes (Telegram, Files, …);
  /// `false` when the sheet was dismissed.
  Future<bool> share({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    required String title,
  });

  /// Lets the user pick any file. `null` when they cancel; throws
  /// [FileTooLargeException] for a file over [maxBytes].
  Future<PickedFile?> pick({required int maxBytes});

  /// When the safety copy was written, or `null` when there is none.
  Future<DateTime?> safetyCopySavedAt();

  /// The safety copy's bytes, or `null` when there is none.
  Future<Uint8List?> readSafetyCopy();

  /// Replaces the safety copy. Written to a temporary file first and then
  /// renamed, so a failure never leaves a half-written copy.
  Future<void> writeSafetyCopy(Uint8List bytes);
}

/// [DeviceFiles] on `share_plus`, `file_picker` and the app's directories.
final class PlatformDeviceFiles implements DeviceFiles {
  /// Next to the database in Application Support (iOS: backed up with the
  /// phone; Android: left out of Auto Backup by the backup rules).
  static const String safetyCopyName = 'restore_safety_copy.json';

  @override
  Future<String> appVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.buildNumber.isEmpty
        ? info.version
        : '${info.version}+${info.buildNumber}';
  }

  @override
  Future<bool> share({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    required String title,
  }) async {
    final dir = Directory(
      p.join((await getTemporaryDirectory()).path, 'share'),
    );
    await dir.create(recursive: true);
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        title: title,
        subject: title,
      ),
    );
    return result.status == ShareResultStatus.success;
  }

  @override
  Future<PickedFile?> pick({required int maxBytes}) async {
    final picked = await FilePicker.pickFile();
    if (picked == null) return null;
    final length = picked.lengthSync() ?? await picked.length();
    if (length != null && length > maxBytes) {
      throw const FileTooLargeException();
    }
    final bytes = await picked.readAsBytes();
    if (bytes.length > maxBytes) throw const FileTooLargeException();
    return PickedFile(name: picked.name, bytes: bytes);
  }

  Future<File> _safetyCopy() async => File(
    p.join((await getApplicationSupportDirectory()).path, safetyCopyName),
  );

  @override
  Future<DateTime?> safetyCopySavedAt() async {
    final file = await _safetyCopy();
    return await file.exists() ? (await file.lastModified()).toUtc() : null;
  }

  @override
  Future<Uint8List?> readSafetyCopy() async {
    final file = await _safetyCopy();
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<void> writeSafetyCopy(Uint8List bytes) async {
    final file = await _safetyCopy();
    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(file.path);
  }
}
