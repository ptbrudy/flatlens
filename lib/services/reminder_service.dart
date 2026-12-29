import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Local reminders for appointments. Nothing leaves the phone.
abstract class ReminderService {
  Future<bool> requestPermission();

  Future<void> schedule({
    required String visitId,
    required DateTime at,
    required String title,
    required String body,
    required String channelName,
  });

  Future<void> cancel(String visitId);

  /// Stable 31-bit id: `String.hashCode` may change between app runs, and then
  /// an old reminder could never be cancelled.
  static int notificationId(String visitId) {
    var hash = 0x811c9dc5;
    for (final unit in visitId.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}

class LocalReminderService implements ReminderService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _ensureReady() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureReady();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    final ios =
        _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> schedule({
    required String visitId,
    required DateTime at,
    required String title,
    required String body,
    required String channelName,
  }) async {
    await _ensureReady();
    await _plugin.zonedSchedule(
      id: ReminderService.notificationId(visitId),
      title: title,
      body: body,
      // The instant is what matters, so UTC avoids needing the phone's zone name.
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'appointments',
          channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      // Inexact: may arrive a few minutes late, but needs no alarm permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(String visitId) async {
    await _ensureReady();
    await _plugin.cancel(id: ReminderService.notificationId(visitId));
  }
}
