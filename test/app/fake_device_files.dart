import 'dart:typed_data';

import 'package:sotuv_daftari/data/platform/device_files.dart';

/// What the share sheet received.
final class SharedFile {
  const SharedFile({
    required this.fileName,
    required this.mimeType,
    required this.bytes,
    required this.title,
  });

  final String fileName;
  final String mimeType;
  final Uint8List bytes;
  final String title;
}

/// The phone's files in tests: the share sheet, the file picker and the
/// restore safety copy, all in memory.
final class FakeDeviceFiles implements DeviceFiles {
  /// Whether the user sends a shared file somewhere (false = dismisses).
  bool shareAccepted = true;

  /// Every file the share sheet was opened with.
  final List<SharedFile> shared = [];

  /// The share sheet can't be opened (throws instead of sharing).
  bool shareFails = false;

  /// The file the user picks next; `null` = cancels the picker.
  PickedFile? nextPick;

  /// The next picked file is over the size limit.
  bool pickTooLarge = false;

  Uint8List? safetyCopy;
  DateTime? safetyCopyAt;

  /// When the safety copy is written (UTC).
  DateTime safetyCopyClock = DateTime.utc(2026, 12, 7, 5, 30);

  /// Writing the safety copy fails (a full disk).
  bool failSafetyCopy = false;

  @override
  Future<String> appVersion() async => '1.0.0+1';

  @override
  Future<bool> share({
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    required String title,
  }) async {
    if (shareFails) throw StateError('no share sheet');
    shared.add(
      SharedFile(
        fileName: fileName,
        mimeType: mimeType,
        bytes: bytes,
        title: title,
      ),
    );
    return shareAccepted;
  }

  @override
  Future<PickedFile?> pick({required int maxBytes}) async {
    if (pickTooLarge) throw const FileTooLargeException();
    return nextPick;
  }

  @override
  Future<DateTime?> safetyCopySavedAt() async => safetyCopyAt;

  @override
  Future<Uint8List?> readSafetyCopy() async => safetyCopy;

  @override
  Future<void> writeSafetyCopy(Uint8List bytes) async {
    if (failSafetyCopy) throw StateError('disk full');
    safetyCopy = bytes;
    safetyCopyAt = safetyCopyClock;
  }
}
