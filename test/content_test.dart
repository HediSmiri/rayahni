import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rayahni/content/areas.dart';
import 'package:rayahni/content/exercises.dart';
import 'package:rayahni/content/tr.dart';

void expectTranslated(Tr t) {
  for (final s in t.all) {
    expect(s.trim(), isNotEmpty);
  }
  expect(t.ar, matches(RegExp(r'[\u0600-\u06FF]')));
  expect(t.fr, isNot(matches(RegExp(r'[\u0600-\u06FF]'))));
  expect(t.en, isNot(matches(RegExp(r'[\u0600-\u06FF]'))));
}

void main() {
  test('every exercise is translated and has a source', () {
    expect(exercises.map((e) => e.id).toSet(), hasLength(35));
    for (final e in exercises) {
      [e.name, e.how, e.why].forEach(expectTranslated);
      expect(e.source, startsWith('https://'), reason: e.id);
      expect(e.areas, isNotEmpty, reason: e.id);
      expect(e.areas.every((a) => a.hasExercises), isTrue, reason: e.id);
    }
  });

  test('our own drawings are in the project', () {
    for (final e in exercises.where((e) => e.frames == 0)) {
      expect(File(e.images.single).existsSync(), isTrue, reason: e.id);
      expect(File(e.thumbnail).existsSync(), isTrue, reason: e.id);
    }
  });

  test('every area with exercises has safety questions and tips', () {
    for (final a in Area.values) {
      expectTranslated(a.label);
      if (!a.hasExercises) {
        expect(safetyQuestions.containsKey(a), isFalse);
        continue;
      }
      expect(safetyQuestions[a], isNotEmpty, reason: a.name);
      expect(tips[a], isNotEmpty, reason: a.name);
    }
  });

  test('every safety question and tip is translated and has a source', () {
    final questions = [
      ...generalQuestions,
      for (final l in safetyQuestions.values) ...l,
    ];
    for (final q in questions) {
      q.items.forEach(expectTranslated);
      expect(q.source, startsWith('https://'));
    }
    for (final t in tips.values.expand((l) => l)) {
      expectTranslated(t.text);
      expect(t.source, startsWith('https://'));
    }
  });

  test('questions start with emergencies and are asked once', () {
    final q = questionsFor({Area.upperBack, Area.lowerBack, Area.knee});
    expect(q.first, generalQuestions.first);
    expect(q.toSet(), hasLength(q.length));
    final order = q.map((e) => e.urgency.index).toList();
    expect(order, [...order]..sort());
  });
}
