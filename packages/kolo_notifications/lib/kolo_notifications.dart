import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// An Android notification channel. The name and description are what the
/// system settings show, so pass them in the app's language.
class KoloChannel {
  const KoloChannel({
    required this.id,
    required this.name,
    required this.description,
  });

  final String id;
  final String name;
  final String description;
}

/// Local notifications shown at a set time. The app decides what, when and in
/// which words.
class KoloNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Call once at startup. [onTap] gets the payload of a tapped notification,
  /// including one that launched the app. Later calls on this object wait for
  /// it, so the caller does not have to.
  Future<void> init({void Function(String payload)? onTap}) =>
      _ready = _init(onTap);

  Future<void> _init(void Function(String payload)? onTap) async {
    tz_data.initializeTimeZones();
    var zone = (await FlutterTimezone.getLocalTimezone()).identifier;
    // Some devices still report the old name, which the database dropped.
    if (zone == 'Europe/Kiev') zone = 'Europe/Kyiv';
    try {
      tz.setLocalLocation(tz.getLocation(zone));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    void tapped(NotificationResponse? response) {
      final payload = response?.payload;
      if (payload != null) onTap?.call(payload);
    }

    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: tapped,
    );

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      tapped(launch?.notificationResponse);
    }
  }

  Future<bool> permissionGranted() async =>
      await _android?.areNotificationsEnabled() ?? true;

  /// Null where the system has nothing to ask.
  Future<bool?> requestPermission() async =>
      _android?.requestNotificationsPermission();

  /// Does nothing when [when] has passed.
  ///
  /// The delivery time is inexact, and may drift by an hour, unless [exact] is
  /// set and the system allows exact alarms; see the README for the permissions.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required KoloChannel channel,
    String? payload,
    bool exact = false,
  }) async {
    await _ready;
    if (when.isBefore(DateTime.now())) return;

    // The permission can be revoked, and the plugin then throws.
    final asExact =
        exact && (await _android?.canScheduleExactNotifications() ?? false);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(when, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: asExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  Future<bool> hasPending() async {
    await _ready;
    return (await _plugin.pendingNotificationRequests()).isNotEmpty;
  }

  Future<void> cancelAll() async {
    await _ready;
    await _plugin.cancelAll();
  }
}
