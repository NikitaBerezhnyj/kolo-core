import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_notifications/kolo_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

const _plugin = MethodChannel('dexterous.com/flutter/local_notifications');
const _timezone = MethodChannel('flutter_timezone');

const _channel = KoloChannel(id: 'c', name: 'Name', description: 'About');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <MethodCall>[];
  late String zone;
  late Map<String, Object?>? launch;
  late List<Object?> pending;
  late bool exactAllowed;

  void mock(MethodChannel channel, Object? Function(MethodCall) answer) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => answer(call));

  setUpAll(AndroidFlutterLocalNotificationsPlugin.registerWith);

  setUp(() {
    calls.clear();
    zone = 'Europe/Kyiv';
    launch = null;
    pending = [];
    exactAllowed = true;
    mock(_timezone, (_) => zone);
    mock(_plugin, (call) {
      calls.add(call);
      return switch (call.method) {
        'initialize' => true,
        'getNotificationAppLaunchDetails' => launch,
        'pendingNotificationRequests' => pending,
        'canScheduleExactNotifications' => exactAllowed,
        _ => null,
      };
    });
  });

  Future<void> schedule(KoloNotifications n, Duration fromNow) => n.schedule(
    id: 7,
    title: 'Title',
    body: 'Body',
    when: DateTime.now().add(fromNow),
    channel: _channel,
    payload: 'p',
  );

  List<MethodCall> scheduled() =>
      calls.where((c) => c.method == 'zonedSchedule').toList();

  test('schedules a future notification on the given channel', () async {
    final notifications = KoloNotifications()..init();

    await schedule(notifications, const Duration(days: 1));

    final args = scheduled().single.arguments as Map;
    expect(args['id'], 7);
    expect(args['payload'], 'p');
    expect(args['timeZoneName'], 'Europe/Kyiv');
    expect((args['platformSpecifics'] as Map)['channelId'], 'c');
  });

  Future<String> modeOf({bool? exact}) async {
    final notifications = KoloNotifications()..init();
    await notifications.schedule(
      id: 1,
      title: 'Title',
      body: 'Body',
      when: DateTime.now().add(const Duration(days: 1)),
      channel: _channel,
      exact: exact ?? false,
    );
    final args = scheduled().single.arguments as Map;
    return (args['platformSpecifics'] as Map)['scheduleMode'] as String;
  }

  test('is inexact unless asked otherwise', () async {
    expect(await modeOf(), 'inexactAllowWhileIdle');
  });

  test('is exact when asked and allowed', () async {
    expect(await modeOf(exact: true), 'exactAllowWhileIdle');
  });

  test('falls back to inexact when exact alarms are not allowed', () async {
    exactAllowed = false;

    expect(await modeOf(exact: true), 'inexactAllowWhileIdle');
  });

  test('skips a time that has passed', () async {
    final notifications = KoloNotifications();
    await notifications.init();

    await schedule(notifications, const Duration(minutes: -1));

    expect(scheduled(), isEmpty);
  });

  test('reads old and unknown time zone names', () async {
    zone = 'Europe/Kiev';
    await KoloNotifications().init();
    expect(tz.local.name, 'Europe/Kyiv');

    zone = 'Nowhere/Nothing';
    await KoloNotifications().init();
    expect(tz.local.name, 'UTC');
  });

  test('hands over the payload that launched the app', () async {
    launch = {
      'notificationLaunchedApp': true,
      'notificationResponse': {
        'notificationResponseType': 0,
        'payload': 'from_launch',
      },
    };
    final tapped = <String>[];

    await KoloNotifications().init(onTap: tapped.add);

    expect(tapped, ['from_launch']);
  });

  test('reports and cancels what is pending', () async {
    final notifications = KoloNotifications();
    await notifications.init();
    expect(await notifications.hasPending(), isFalse);

    pending = [
      {'id': 1, 'title': 't', 'body': 'b', 'payload': ''},
    ];
    expect(await notifications.hasPending(), isTrue);

    await notifications.cancelAll();
    expect(calls.last.method, 'cancelAll');
  });
}
