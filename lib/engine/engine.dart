import 'dart:math';

import '../content/areas.dart';
import '../content/exercises.dart';
import 'models.dart';

/// One exercise in a session, with the dose for today.
class SessionItem {
  const SessionItem(this.exercise, this.sets, this.reps);

  final Exercise exercise;
  final int sets;
  final int reps;

  int get sides => exercise.perSide ? 2 : 1;

  int get secondsPerSide =>
      sets * reps * (exercise.holdSeconds + movementSeconds);

  int get seconds => secondsPerSide * sides;

  /// Time to move in and out of a repetition.
  static const movementSeconds = 4;

  /// Time to read and get into position before each exercise.
  static const prepareSeconds = 10;
}

/// The rules that build and adapt a program. They are fixed and predictable:
/// the same answers always give the same sessions.
abstract final class Engine {
  static const minAge = 18;

  /// Whether [e] suits this person at this point of the program.
  static bool isSuitable(Exercise e, Profile p, Program g) {
    final areas = g.areas;
    if (g.avoided.contains(e.id)) return false;
    if (e.areas.intersection(areas).isEmpty) return false;
    if (e.stresses.difference(e.areas).intersection(areas).isNotEmpty) {
      return false;
    }
    if (e.position == Position.floor && !p.canUseFloor) return false;
    if (e.tags.contains(Tag.balance) && !p.goodBalance) return false;
    if (e.tags.contains(Tag.highLoad)) {
      if ((p.bmi ?? 0) >= 30) return false;
      if (g.level == 1 && !p.active) return false;
    }
    if (areas.contains(Area.lowerBack)) {
      if (e.tags.contains(Tag.flexion) &&
          p.backTrigger != BackTrigger.standing) {
        return false;
      }
      if (e.tags.contains(Tag.extension) &&
          p.backTrigger != BackTrigger.bending) {
        return false;
      }
    }
    return true;
  }

  /// Chosen areas for which no exercise suits this person. The app says so
  /// and points to a professional instead of offering something unsuitable.
  static Set<Area> uncoveredAreas(Profile p, Program g) => {
    for (final a in g.areas)
      if (!exercises.any((e) => e.areas.contains(a) && isSuitable(e, p, g))) a,
  };

  /// Today's dose: about half of the source's at level 1, all of it at 3.
  static SessionItem dose(Exercise e, int level) {
    final reps = max(1, (e.reps * (level + 1) / 4).ceil());
    return SessionItem(e, min(e.sets, level), reps);
  }

  static List<SessionItem> buildSession(Profile p, Program g) {
    final pool = exercises.where((e) => isSuitable(e, p, g)).toList();
    return _fill(pool, g, g.minutes * 60, g.level);
  }

  /// Three gentle minutes for a hard day: no strengthening, lowest dose.
  static List<SessionItem> buildGentleSession(Profile p, Program g) {
    final pool = exercises
        .where((e) => e.phase != Phase.strength && isSuitable(e, p, g))
        .toList();
    return _fill(pool, g, 3 * 60, 1);
  }

  static List<SessionItem> _fill(
    List<Exercise> pool,
    Program g,
    int budget,
    int level,
  ) {
    final pain = g.currentPain;
    final areas = g.areas.toList()
      ..sort((a, b) {
        final byPain = pain[b]!.compareTo(pain[a]!);
        return byPain != 0 ? byPain : a.index.compareTo(b.index);
      });
    if (areas.isEmpty || pool.isEmpty) return const [];

    final chosen = <String, SessionItem>{};
    var used = 0;
    int cost(SessionItem i) => i.seconds + SessionItem.prepareSeconds;

    // The worst area gets half of the time, the others share the rest.
    void fillArea(Area area, int areaBudget) {
      var spent = 0;
      for (final c in chosen.values) {
        if (c.exercise.areas.contains(area)) spent += cost(c);
      }
      for (final e in _rotated(pool, area, g.results.length)) {
        if (chosen.containsKey(e.id)) continue;
        final item = dose(e, level);
        if (spent + cost(item) > areaBudget) continue;
        if (used + cost(item) > budget) continue;
        chosen[e.id] = item;
        spent += cost(item);
        used += cost(item);
      }
    }

    for (var i = 0; i < areas.length; i++) {
      final share = areas.length == 1
          ? budget
          : i == 0
          ? budget ~/ 2
          : budget ~/ 2 ~/ (areas.length - 1);
      fillArea(areas[i], share);
    }
    // Use what is left, the worst area first again.
    for (final a in areas) {
      fillArea(a, budget);
    }
    if (chosen.isEmpty) {
      final shortest = pool
          .map((e) => dose(e, level))
          .reduce((a, b) => cost(a) <= cost(b) ? a : b);
      return [shortest];
    }
    return _ordered(chosen.values.toList());
  }

  /// Exercises for [area], alternating phases so that short sessions stay
  /// balanced, and starting further along each day for variety.
  static List<Exercise> _rotated(List<Exercise> pool, Area area, int day) {
    final byPhase = [
      for (final phase in Phase.values)
        [
          for (final e in pool)
            if (e.areas.contains(area) && e.phase == phase) e,
        ],
    ];
    final out = <Exercise>[];
    final longest = byPhase.map((l) => l.length).reduce(max);
    for (var i = 0; i < longest; i++) {
      for (final list in byPhase) {
        if (i < list.length) out.add(list[(i + day) % list.length]);
      }
    }
    return out;
  }

  /// Warm-up, stretches, strengthening, then a stretch to cool down.
  static List<SessionItem> _ordered(List<SessionItem> items) {
    List<SessionItem> of(Phase p) =>
        items.where((i) => i.exercise.phase == p).toList();
    final stretches = of(Phase.stretch);
    final strength = of(Phase.strength);
    final coolDown = strength.isNotEmpty && stretches.isNotEmpty
        ? [stretches.removeLast()]
        : <SessionItem>[];
    return [...of(Phase.mobility), ...stretches, ...strength, ...coolDown];
  }

  static int sessionSeconds(List<SessionItem> items) =>
      items.fold(0, (sum, i) => sum + i.seconds + SessionItem.prepareSeconds);

  /// A lighter replacement for an exercise that hurt, or null.
  static Exercise? lighterAlternative(
    Exercise hurt,
    Profile p,
    Program g,
    Set<String> inSession,
  ) {
    final options = exercises.where(
      (e) =>
          e.id != hurt.id &&
          !inSession.contains(e.id) &&
          e.phase.index <= hurt.phase.index &&
          !e.tags.contains(Tag.highLoad) &&
          e.areas.intersection(hurt.areas).isNotEmpty &&
          isSuitable(e, p, g),
    );
    if (options.isEmpty) return null;
    return options.reduce((a, b) => a.phase.index <= b.phase.index ? a : b);
  }

  /// Applies what the user reported after a session.
  ///
  /// Pain up: go down a level, and at the lowest level drop strengthening
  /// for the area that got worse. Pain up twice in a row: stop.
  /// Two comfortable sessions in a row: go up a level.
  static Program applyResult(Program g, SessionResult r) {
    final before = g.currentPain;
    final worse = {
      for (final e in r.pain.entries)
        if (e.value > (before[e.key] ?? 0)) e.key,
    };
    final results = [...g.results, r];

    if (worse.isNotEmpty) {
      final rises = g.rises + 1;
      return g.copyWith(
        results: results,
        rises: rises,
        comfortable: 0,
        level: max(1, g.level - 1),
        stopped: rises >= 2,
        avoided: {
          ...g.avoided,
          if (g.level == 1)
            for (final e in exercises)
              if (e.phase == Phase.strength &&
                  e.areas.intersection(worse).isNotEmpty)
                e.id,
        },
      );
    }
    if (r.effort == Effort.hard) {
      return g.copyWith(
        results: results,
        rises: 0,
        comfortable: 0,
        level: max(1, g.level - 1),
      );
    }
    // A gentle session says nothing about being ready for more.
    final comfortable = r.gentle ? g.comfortable : g.comfortable + 1;
    final up = comfortable >= 2 && g.level < 3;
    return g.copyWith(
      results: results,
      rises: 0,
      comfortable: up ? 0 : comfortable,
      level: up ? g.level + 1 : g.level,
    );
  }
}
