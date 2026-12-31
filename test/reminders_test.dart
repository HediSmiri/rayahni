import 'package:flutter_test/flutter_test.dart';
import 'package:rayahni/content/areas.dart';
import 'package:rayahni/engine/models.dart';
import 'package:rayahni/services/reminders.dart';

void main() {
  // Friday 1 January 2027, 10:00.
  final now = DateTime(2027, 1, 1, 10);
  final program = Program(
    start: now,
    startPain: const {Area.neck: 5},
    minutes: 10,
    weekdays: const {DateTime.friday, DateTime.monday},
  );
  const settings = ReminderSettings(enabled: true, minuteOfDay: 18 * 60);

  test('reminds on training days, twice when asked', () {
    final r = upcomingReminders(now, program, settings);
    expect(r.take(3), [
      DateTime(2027, 1, 1, 18),
      DateTime(2027, 1, 1, 19),
      DateTime(2027, 1, 4, 18),
    ]);
    expect(
      upcomingReminders(now, program, settings.copyWith(second: false)),
      hasLength(8),
    );
  });

  test('stays silent once today is done, stopped or switched off', () {
    final done = program.copyWith(
      results: [
        SessionResult(
          date: now,
          pain: const {Area.neck: 5},
          effort: Effort.ok,
          seconds: 300,
        ),
      ],
    );
    expect(
      upcomingReminders(now, done, settings).first,
      DateTime(2027, 1, 4, 18),
    );
    expect(
      upcomingReminders(now, program.copyWith(stopped: true), settings),
      isEmpty,
    );
    expect(upcomingReminders(now, program, const ReminderSettings()), isEmpty);
  });

  test('never plans more than iOS allows', () {
    final daily = program.copyWith(weekdays: {1, 2, 3, 4, 5, 6, 7});
    // Four more slots are used by the stand-up reminders.
    expect(
      upcomingReminders(now, daily, settings).length + 4,
      lessThanOrEqualTo(64),
    );
  });

  test('uses the other time for the 30 days of Ramadan only', () {
    final s = settings.copyWith(
      ramadanStart: () => DateTime(2027, 2, 8),
      ramadanMinuteOfDay: 21 * 60,
    );
    expect(s.minuteFor(DateTime(2027, 2, 7)), 18 * 60);
    expect(s.minuteFor(DateTime(2027, 2, 8)), 21 * 60);
    expect(s.minuteFor(DateTime(2027, 3, 9)), 21 * 60);
    expect(s.minuteFor(DateTime(2027, 3, 10)), 18 * 60);
  });
}
