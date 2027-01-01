import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'progress.dart';
import 'strings.dart';

/// One gentle local reminder a day ("Milo misses you!").
///
/// Everything stays on the phone: no push service, no accounts and no network.
/// Notifications are scheduled for the next seven days at the time a grown-up
/// picks, and scheduled again whenever the app starts.
class Reminders {
  Reminders._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _daysAhead = 7;
  static bool _ready = false;

  /// Sets the notification plugin up. Safe to call more than once.
  static Future<void> init() async {
    if (!Platform.isAndroid || _ready) return;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _ready = true;
      if (Progress.instance.remindersOn) await schedule();
    } catch (_) {
      // A phone without notification support still gets the whole app.
      _ready = false;
    }
  }

  /// Asks Android 13+ for notification permission.
  /// Returns true when notifications may be shown.
  static Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Schedules the reminder for the next seven days at the saved time.
  static Future<void> schedule() async {
    if (!Platform.isAndroid || !_ready) return;
    try {
      await cancel();
      final now = DateTime.now();
      final hour = Progress.instance.reminderHour;
      final minute = Progress.instance.reminderMinute;
      // The channel id never changes, because Android keys the channel on it.
      // Its label and description are shown in the phone's settings, so they
      // stay neutral instead of naming a friend the child may not have picked.
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'milo_daily_reminder',
          'Learning reminders',
          channelDescription: 'A gentle daily reminder to come and play',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );

      for (var day = 0; day < _daysAhead; day++) {
        final when = DateTime(
          now.year,
          now.month,
          now.day,
          hour,
          minute,
        ).add(Duration(days: day));
        if (!when.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id: day,
          title: S.reminderTitle,
          body: S.reminderBody,
          // TZDateTime.from keeps the same moment in time, so the reminder
          // lands at the phone's own clock time even though the app does not
          // need a time zone database lookup.
          scheduledDate: tz.TZDateTime.from(when, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (_) {
      // Scheduling is best effort; the app keeps working either way.
    }
  }

  static Future<void> cancel() async {
    if (!Platform.isAndroid || !_ready) return;
    try {
      for (var day = 0; day < _daysAhead; day++) {
        await _plugin.cancel(id: day);
      }
    } catch (_) {
      // Nothing to cancel.
    }
  }
}
