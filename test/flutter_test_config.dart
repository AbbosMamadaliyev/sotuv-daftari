import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the bundled fonts so widget and golden tests render real text and
/// icons instead of the Ahem test font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFont('Onest', [
    'assets/fonts/onest/Onest-Regular.ttf',
    'assets/fonts/onest/Onest-Medium.ttf',
    'assets/fonts/onest/Onest-SemiBold.ttf',
    'assets/fonts/onest/Onest-Bold.ttf',
  ]);
  await _loadFont('Phosphor', ['assets/fonts/phosphor/Phosphor.ttf']);
  await _loadFont('PhosphorFill', ['assets/fonts/phosphor/Phosphor-Fill.ttf']);
  await testMain();
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(File(path).readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}
