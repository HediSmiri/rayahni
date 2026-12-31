import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rayahni/content/areas.dart';
import 'package:rayahni/content/exercises.dart';
import 'package:rayahni/engine/engine.dart';
import 'package:rayahni/engine/models.dart';

const adult = Profile(age: 35);

Program program(
  Map<Area, int> pain, {
  int minutes = 15,
  int level = 1,
  Set<String> avoided = const {},
}) => Program(
  start: DateTime(2027),
  startPain: pain,
  minutes: minutes,
  weekdays: const {1, 3, 5},
  level: level,
  avoided: avoided,
);

SessionResult result(Map<Area, int> pain, [Effort effort = Effort.ok]) =>
    SessionResult(
      date: DateTime(2027),
      pain: pain,
      effort: effort,
      seconds: 600,
    );

Set<String> ids(List<SessionItem> s) => s.map((i) => i.exercise.id).toSet();

void main() {
  final areas = Area.values.where((a) => a.hasExercises);

  group('sessions', () {
    test('exist for each area for an adult without limits', () {
      for (final a in areas) {
        final s = Engine.buildSession(adult, program({a: 5}));
        expect(s, isNotEmpty, reason: a.name);
      }
    });

    test('contain nothing unsuitable for a very limited person', () {
      const limited = Profile(
        age: 70,
        weightKg: 110,
        heightCm: 170,
        canUseFloor: false,
        goodBalance: false,
        active: false,
      );
      for (final a in areas) {
        final g = program({a: 5});
        final s = Engine.buildSession(limited, g);
        expect(Engine.uncoveredAreas(limited, g).isEmpty, s.isNotEmpty);
        for (final i in s) {
          expect(i.exercise.position, isNot(Position.floor));
          expect(i.exercise.tags, isNot(contains(Tag.balance)));
          expect(i.exercise.tags, isNot(contains(Tag.highLoad)));
        }
      }
      // Every hip exercise needs the floor or balance, so none is offered.
      expect(Engine.uncoveredAreas(limited, program({Area.hip: 5})), {
        Area.hip,
      });
    });

    test('stay within the chosen time', () {
      for (final a in areas) {
        for (final b in areas) {
          for (final m in [5, 10, 15, 20]) {
            for (final level in [1, 2, 3]) {
              final s = Engine.buildSession(
                adult,
                program({a: 7, b: 3}, minutes: m, level: level),
              );
              expect(Engine.sessionSeconds(s), lessThanOrEqualTo(m * 60));
            }
          }
        }
      }
    });

    test('never go above the dose of the source', () {
      for (final e in exercises) {
        for (final level in [1, 2, 3]) {
          final d = Engine.dose(e, level);
          expect(d.reps, lessThanOrEqualTo(e.reps));
          expect(d.sets, lessThanOrEqualTo(e.sets));
        }
        expect(Engine.dose(e, 3).reps, e.reps);
      }
    });

    test('give the worst area the most time', () {
      final s = Engine.buildSession(
        adult,
        program({Area.knee: 8, Area.neck: 2}, minutes: 10),
      );
      int time(Area a) => s
          .where((i) => i.exercise.areas.contains(a))
          .fold(0, (t, i) => t + i.seconds);
      expect(time(Area.knee), greaterThan(time(Area.neck)));
      expect(time(Area.neck), greaterThan(0));
    });

    test('start with mobility and end with a stretch after strengthening', () {
      final s = Engine.buildSession(adult, program({Area.lowerBack: 5}));
      expect(s.first.exercise.phase, Phase.mobility);
      if (s.any((i) => i.exercise.phase == Phase.strength)) {
        expect(s.last.exercise.phase, Phase.stretch);
      }
    });

    test('leave out exercises that load another painful area', () {
      final s = ids(
        Engine.buildSession(
          adult,
          program({Area.upperBack: 5, Area.wrist: 5}, minutes: 20),
        ),
      );
      expect(s, isNot(contains('cat_cow')));
      expect(s, isNot(contains('bird_dog')));
    });

    test('respect what makes back pain worse', () {
      bool ok(String id, BackTrigger t) => Engine.isSuitable(
        exerciseById[id]!,
        Profile(age: 35, backTrigger: t),
        program({Area.lowerBack: 5}),
      );
      expect(ok('press_up', BackTrigger.bending), isTrue);
      expect(ok('knee_to_chest', BackTrigger.bending), isFalse);
      expect(ok('press_up', BackTrigger.standing), isFalse);
      expect(ok('knee_to_chest', BackTrigger.standing), isTrue);
      expect(ok('press_up', BackTrigger.unsure), isFalse);
      expect(ok('knee_to_chest', BackTrigger.unsure), isFalse);
    });

    test('are gentle and short on a hard day', () {
      for (final a in areas) {
        final s = Engine.buildGentleSession(adult, program({a: 6}, level: 3));
        expect(s, isNotEmpty, reason: a.name);
        expect(s.any((i) => i.exercise.phase == Phase.strength), isFalse);
        expect(Engine.sessionSeconds(s), lessThanOrEqualTo(180));
      }
    });

    test('vary from day to day', () {
      var g = program({Area.lowerBack: 5}, minutes: 5);
      final first = ids(Engine.buildSession(adult, g));
      g = g.copyWith(
        results: [
          result({Area.lowerBack: 5}),
        ],
      );
      expect(ids(Engine.buildSession(adult, g)), isNot(first));
    });
  });

  group('adaptation', () {
    test('goes up only after two comfortable sessions', () {
      var g = program({Area.knee: 5});
      g = Engine.applyResult(g, result({Area.knee: 5}));
      expect(g.level, 1);
      g = Engine.applyResult(g, result({Area.knee: 4}, Effort.easy));
      expect(g.level, 2);
    });

    test('goes down after a hard session', () {
      final g = Engine.applyResult(
        program({Area.knee: 5}, level: 2),
        result({Area.knee: 5}, Effort.hard),
      );
      expect(g.level, 1);
      expect(g.stopped, isFalse);
    });

    test('lightens when pain rises, and stops the second time in a row', () {
      var g = program({Area.knee: 5});
      g = Engine.applyResult(g, result({Area.knee: 6}));
      expect(g.stopped, isFalse);
      expect(g.avoided, contains('half_squat'));
      g = Engine.applyResult(g, result({Area.knee: 7}));
      expect(g.stopped, isTrue);
    });

    test('forgets a rise once a session goes well', () {
      var g = program({Area.knee: 5});
      g = Engine.applyResult(g, result({Area.knee: 6}));
      g = Engine.applyResult(g, result({Area.knee: 6}));
      g = Engine.applyResult(g, result({Area.knee: 7}));
      expect(g.stopped, isFalse);
    });

    test('notices a rise in any one area', () {
      final g = Engine.applyResult(
        program({Area.knee: 5, Area.neck: 5}),
        result({Area.knee: 2, Area.neck: 6}),
      );
      expect(g.rises, 1);
    });

    test('offers a replacement that is not already in the session', () {
      final g = program({Area.knee: 5});
      final hurt = exerciseById['half_squat']!;
      final inSession = ids(Engine.buildSession(adult, g));
      final alt = Engine.lighterAlternative(hurt, adult, g, inSession);
      expect(inSession, isNot(contains(alt?.id)));
      expect(alt?.id, isNot('half_squat'));
    });
  });

  test('a serious condition needs a doctor first', () {
    const p = Profile(age: 40, conditions: {Condition.heart});
    expect(p.needsDoctorFirst, isTrue);
    expect(adult.needsDoctorFirst, isFalse);
  });

  test('profile and program survive saving', () {
    final g = Engine.applyResult(
      program({Area.knee: 5}, avoided: {'bridge'}),
      result({Area.knee: 6}),
    );
    Object roundTrip(Object j) => jsonDecode(jsonEncode(j)) as Object;
    expect(
      Program.fromJson(roundTrip(g.toJson()) as Map<String, dynamic>).toJson(),
      g.toJson(),
    );
    const p = Profile(
      age: 40,
      weightKg: 80,
      heightCm: 180,
      conditions: {Condition.pregnancy},
      doctorAgreed: true,
    );
    expect(
      Profile.fromJson(roundTrip(p.toJson()) as Map<String, dynamic>).toJson(),
      p.toJson(),
    );
  });
}
