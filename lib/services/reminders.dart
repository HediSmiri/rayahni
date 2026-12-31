import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../content/strings.dart';
import '../engine/models.dart';

class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.minuteOfDay = 18 * 60,
    this.second = true,
    this.standUp = false,
    this.ramadanStart,
    this.ramadanMinuteOfDay = 21 * 60,
  });

  final bool enabled;
  final int minuteOfDay;

  /// One more reminder an hour later when the session is not done.
  final bool second;

  /// Short reminders to stand up during working hours.
  final bool standUp;

  /// First day of Ramadan. The other time applies for 30 days from it.
  final DateTime? ramadanStart;
  final int ramadanMinuteOfDay;

  bool isRamadan(DateTime day) {
    final s = ramadanStart;
    if (s == null) return false;
    final n = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(s.year, s.month, s.day)).inDays;
    return n >= 0 && n < 30;
  }

  int minuteFor(DateTime day) =>
      isRamadan(day) ? ramadanMinuteOfDay : minuteOfDay;

  ReminderSettings copyWith({
    bool? enabled,
    int? minuteOfDay,
    bool? second,
    bool? standUp,
    DateTime? Function()? ramadanStart,
    int? ramadanMinuteOfDay,
  }) => ReminderSettings(
    enabled: enabled ?? this.enabled,
    minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    second: second ?? this.second,
    standUp: standUp ?? this.standUp,
    ramadanStart: ramadanStart == null ? this.ramadanStart : ramadanStart(),
    ramadanMinuteOfDay: ramadanMinuteOfDay ?? this.ramadanMinuteOfDay,
  );

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'minuteOfDay': minuteOfDay,
    'second': second,
    'standUp': standUp,
    'ramadanStart': ramadanStart?.toIso8601String(),
    'ramadanMinuteOfDay': ramadanMinuteOfDay,
  };

  factory ReminderSettings.fromJson(Map<String, dynamic> j) => ReminderSettings(
    enabled: j['enabled'] as bool,
    minuteOfDay: j['minuteOfDay'] as int,
    second: j['second'] as bool,
    standUp: j['standUp'] as bool,
    ramadanStart: j['ramadanStart'] == null
        ? null
        : DateTime.parse(j['ramadanStart'] as String),
    ramadanMinuteOfDay: j['ramadanMinuteOfDay'] as int,
  );
}

/// Session reminders for the next four weeks, in order.
List<DateTime> upcomingReminders(
  DateTime now,
  Program program,
  ReminderSettings settings,
) {
  if (!settings.enabled || program.stopped || program.finished) return const [];
  final out = <DateTime>[];
  for (var i = 0; i < 28; i++) {
    final day = DateTime(now.year, now.month, now.day + i);
    if (!program.isTrainingDay(day) || program.doneOn(day)) continue;
    final minute = settings.minuteFor(day);
    for (final m in [minute, if (settings.second) minute + 60]) {
      final at = DateTime(day.year, day.month, day.day, 0, m);
      if (at.isAfter(now)) out.add(at);
    }
  }
  return out;
}

const _snoozeId = 'snooze';
const _snoozeMinutes = 15;

/// Runs in its own isolate when the app is closed.
@pragma('vm:entry-point')
Future<void> _onAction(NotificationResponse r) async {
  final payload = r.payload;
  if (r.actionId != _snoozeId || payload == null) return;
  final data = jsonDecode(payload) as Map<String, dynamic>;
  tzdata.initializeTimeZones();
  await FlutterLocalNotificationsPlugin().zonedSchedule(
    id: 9999,
    title: data['title'] as String,
    body: data['body'] as String,
    scheduledDate: tz.TZDateTime.now(tz.UTC)
        .add(const Duration(minutes: _snoozeMinutes)),
    notificationDetails: Reminders._details(data['lang'] as String),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );
}

class Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onAction,
      onDidReceiveBackgroundNotificationResponse: _onAction,
    );
    _ready = true;
  }

  /// Asks for permission. False when the user refused.
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    try {
      await _init();
      final android = _android;
      if (android != null) {
        final ok = await android.requestNotificationsPermission() ?? true;
        if (ok && await android.canScheduleExactNotifications() == false) {
          await android.requestExactAlarmsPermission();
        }
        return ok;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true) ??
          false;
    } on Object catch (e) {
      debugPrint('Reminders unavailable: $e');
      return false;
    }
  }

  static NotificationDetails _details(String lang) => NotificationDetails(
    android: AndroidNotificationDetails(
      'sessions',
      S.reminderChannel.of(lang),
      importance: Importance.high,
      priority: Priority.high,
      actions: [AndroidNotificationAction(_snoozeId, S.snooze.of(lang))],
    ),
    iOS: const DarwinNotificationDetails(),
  );

  /// Replaces every planned reminder.
  Future<void> reschedule({
    required Program? program,
    required ReminderSettings settings,
    required String lang,
  }) async {
    if (kIsWeb) return;
    try {
      await _init();
      await _plugin.cancelAll();
      if (program == null || !settings.enabled || program.stopped) return;
      final exact = await _android?.canScheduleExactNotifications() ?? true;
      final mode = exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
      final title = S.reminderTitle.of(lang);
      final body = S.reminderBody.of(lang);
      var id = 1;
      for (final at in upcomingReminders(DateTime.now(), program, settings)) {
        await _plugin.zonedSchedule(
          id: id++,
          title: title,
          body: body,
          payload: jsonEncode({'title': title, 'body': body, 'lang': lang}),
          scheduledDate: tz.TZDateTime.from(at, tz.local),
          notificationDetails: _details(lang),
          androidScheduleMode: mode,
        );
      }
      if (settings.standUp && !program.finished) {
        final now = tz.TZDateTime.now(tz.local);
        for (final hour in [10, 12, 15, 17]) {
          var at = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
          if (!at.isAfter(now)) {
            at = tz.TZDateTime(
              tz.local,
              now.year,
              now.month,
              now.day + 1,
              hour,
            );
          }
          await _plugin.zonedSchedule(
            id: 1000 + hour,
            title: S.standUpTitle.of(lang),
            body: S.standUpBody.of(lang),
            scheduledDate: at,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                'stand_up',
                S.standUpChannel.of(lang),
              ),
              iOS: const DarwinNotificationDetails(),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.time,
          );
        }
      }
    } on Object catch (e) {
      debugPrint('Reminders unavailable: $e');
    }
  }
}
