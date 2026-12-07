import 'package:equatable/equatable.dart';

/// A debt reminder as the phone shows it.
final class ScheduledReminder extends Equatable {
  const ScheduledReminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;

  /// Wall-clock local time; the scheduler places it in the phone's current
  /// time zone.
  final DateTime at;
  final String title;
  final String body;

  /// Given back when the reminder is tapped (the customer key).
  final String payload;

  @override
  List<Object?> get props => [id, at, title, body, payload];
}

/// Local notifications for debt reminders (spec §4.7.9). No push server:
/// everything is scheduled on the phone.
abstract interface class ReminderScheduler {
  /// Sets the plugin up (never asks for permission). [onOpen] gets the
  /// payload of a reminder the user taps while the app runs.
  Future<void> init({required void Function(String payload) onOpen});

  /// The payload of the reminder whose tap launched the app, if any.
  Future<String?> launchPayload();

  /// Whether the phone lets the app show notifications.
  Future<bool> isPermitted();

  /// Whether the app has asked for permission on this phone before. Not
  /// allowed and never asked is not "refused": the phones report both the
  /// same way. Kept with the app's files, not in the book, so a backup
  /// restored on another phone starts unasked.
  Future<bool> hasAsked();

  /// Asks the phone for permission (the system prompt appears only while
  /// the user hasn't answered it yet) and remembers that it asked. Returns
  /// whether it is granted.
  Future<bool> requestPermission();

  /// Makes [reminders] exactly the app's pending reminders: new ones are
  /// scheduled, changed ones replaced, missing ones cancelled. A time-zone
  /// change since the last call reschedules everything at the same local
  /// wall-clock time; so does a change in permission (iOS drops what was
  /// scheduled before the user allowed notifications). [channelName] /
  /// [channelDescription] name the Android notification channel.
  Future<void> replaceAll(
    List<ScheduledReminder> reminders, {
    required String channelName,
    required String channelDescription,
  });

  /// The phone's notification settings for this app.
  Future<void> openSettings();
}
