import 'package:flutter/foundation.dart';
import 'package:sotuv_daftari/domain/repositories/book_repository.dart';
import 'package:sotuv_daftari/domain/repositories/settings_repository.dart';

/// Whether the first-launch screens are behind us (spec §5.11). The router
/// sends every location to them until this is open, and sends them to Home
/// after. One-way: once open it stays open for the run, so back can never
/// return to the first-launch screens.
final class SetUpGate {
  SetUpGate({required bool open}) : _open = ValueNotifier(open);

  final ValueNotifier<bool> _open;

  /// Notifies when the gate opens (the router's refresh).
  Listenable get changes => _open;

  bool get isOpen => _open.value;

  void open() => _open.value = true;

  void dispose() => _open.dispose();
}

/// Whether this phone's book is set up, read before the first frame. A book
/// that already holds data counts as set up even without the flag (installs
/// from before onboarding existed, a phone backup restored by the system):
/// the flag is written then, so the first-launch screens never show over
/// real data.
Future<bool> resolveSetUp({
  required SettingsRepository settings,
  required BookRepository books,
}) async {
  if ((await settings.load()).onboardingDone) return true;
  if ((await books.loadBook()).isEmpty) return false;
  await settings.completeOnboarding();
  return true;
}
