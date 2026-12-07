import 'dart:async';

import 'package:sotuv_daftari/data/platform/reminder_scheduler.dart';

/// The phone's notifications in tests: what is pending, whether the app may
/// notify, and how a permission request is answered.
final class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({
    this.permitted = false,
    this.asked = false,
    this.grantOnRequest = true,
  });

  /// Whether the phone currently lets the app notify.
  bool permitted;

  /// Whether the app asked for permission on this phone before.
  bool asked;

  /// The answer to the next permission prompt.
  bool grantOnRequest;

  /// When set, the next prompt stays up until this completes (the answer).
  Completer<bool>? prompt;

  /// The payload of the reminder that launched the app.
  String? launchedWith;

  int permissionRequests = 0;
  int settingsOpened = 0;
  int replaceCalls = 0;
  String? channelName;

  /// The pending reminders after the last [replaceAll].
  List<ScheduledReminder> pending = const [];

  void Function(String payload)? _onOpen;

  /// The user taps a shown reminder.
  void tap(String payload) => _onOpen!(payload);

  @override
  Future<void> init({required void Function(String payload) onOpen}) async =>
      _onOpen = onOpen;

  @override
  Future<String?> launchPayload() async => launchedWith;

  @override
  Future<bool> isPermitted() async => permitted;

  @override
  Future<bool> hasAsked() async => asked;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    asked = true;
    final shown = prompt;
    prompt = null;
    permitted = shown == null ? grantOnRequest : await shown.future;
    return permitted;
  }

  @override
  Future<void> replaceAll(
    List<ScheduledReminder> reminders, {
    required String channelName,
    required String channelDescription,
  }) async {
    replaceCalls++;
    this.channelName = channelName;
    pending = List.unmodifiable(reminders);
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}
