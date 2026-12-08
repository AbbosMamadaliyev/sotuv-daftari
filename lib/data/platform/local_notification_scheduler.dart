import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sotuv_daftari/data/platform/reminder_scheduler.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// [ReminderScheduler] on `flutter_local_notifications`. Android uses
/// inexact alarms (no exact-alarm permission; a reminder may come a few
/// minutes late), iOS shows reminders while the app is open too.
final class LocalNotificationScheduler implements ReminderScheduler {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  /// What this run scheduled; `null` until the first [replaceAll] (which
  /// clears whatever an earlier run left pending).
  Map<int, ScheduledReminder>? _pending;

  /// The time zone [_pending] was scheduled in.
  String? _zone;

  /// Whether the phone allowed notifications when [_pending] was scheduled.
  bool? _allowed;

  static const String _channelId = 'debt_reminders';

  @override
  Future<void> init({required void Function(String payload) onOpen}) =>
      _ready ??= _init(onOpen);

  Future<void> _init(void Function(String payload) onOpen) async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) onOpen(payload);
      },
    );
  }

  @override
  Future<String?> launchPayload() async {
    await _ready;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    final payload = details.notificationResponse?.payload;
    return payload == null || payload.isEmpty ? null : payload;
  }

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> isPermitted() async {
    await _ready;
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS =>
        (await _ios?.checkPermissions())?.isEnabled ?? false,
      TargetPlatform.android =>
        await _android?.areNotificationsEnabled() ?? false,
      _ => false,
    };
  }

  @override
  Future<bool> hasAsked() async {
    try {
      return await (await _askedMarker()).exists();
    } on Object catch (error) {
      debugPrint('[reminders] asked marker: $error');
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    await _ready;
    try {
      await (await _askedMarker()).writeAsString('');
    } on Object catch (error) {
      debugPrint('[reminders] asked marker: $error');
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS =>
        await _ios?.requestPermissions(alert: true, sound: true) ?? false,
      TargetPlatform.android =>
        await _android?.requestNotificationsPermission() ?? false,
      _ => false,
    };
  }

  @override
  Future<void> replaceAll(
    List<ScheduledReminder> reminders, {
    required String channelName,
    required String channelDescription,
  }) async {
    await _ready;
    final zone = await _localZone();
    // iOS drops requests made before the user allowed notifications: once
    // allowed (the prompt, or the phone's settings), schedule everything
    // again.
    final allowed = await isPermitted();
    if (zone != _zone || allowed != _allowed) {
      _zone = zone;
      _allowed = allowed;
      _pending = null;
    }
    var pending = _pending;
    if (pending == null) {
      await _plugin.cancelAllPendingNotifications();
      pending = {};
    }
    final wanted = {for (final r in reminders) r.id: r};
    final now = DateTime.now();
    for (final old in pending.values) {
      // One whose time has passed was delivered: leave it in the
      // notification centre.
      if (!wanted.containsKey(old.id) && old.at.isAfter(now)) {
        await _plugin.cancel(id: old.id);
      }
    }
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: true,
      ),
    );
    for (final reminder in wanted.values) {
      if (pending[reminder.id] == reminder) continue;
      final at = reminder.at;
      await _plugin.zonedSchedule(
        id: reminder.id,
        scheduledDate: tz.TZDateTime(
          tz.local,
          at.year,
          at.month,
          at.day,
          at.hour,
          at.minute,
          at.second,
        ),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: reminder.title,
        body: reminder.body,
        payload: reminder.payload,
      );
    }
    _pending = wanted;
  }

  /// An empty file in the app's cache directory: the app has asked for
  /// permission on this phone. Caches are never part of a phone backup
  /// (iCloud, Google), so a new phone restored from one starts unasked; if
  /// the system clears the cache, the app just asks again — the phone then
  /// answers without a prompt when the user already decided.
  Future<File> _askedMarker() async => File(
    '${(await getApplicationCacheDirectory()).path}/notifications_asked',
  );

  /// Sets `tz.local` to the phone's time zone and returns its name.
  Future<String> _localZone() async {
    try {
      final name = (await FlutterTimezone.getLocalTimezone()).identifier;
      tz.setLocalLocation(tz.getLocation(name));
      return name;
    } on Object catch (error) {
      // Unknown zone name: keep the last one (UTC at first).
      debugPrint('[reminders] time zone: $error');
      return tz.local.name;
    }
  }

  @override
  Future<void> openSettings() async {
    await _ready;
    await switch (defaultTargetPlatform) {
      TargetPlatform.iOS => _ios?.openAppNotificationSettings(),
      TargetPlatform.android => _android?.openAppNotificationSettings(),
      _ => null,
    };
  }
}
