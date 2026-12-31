import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rayahni/app_state.dart';
import 'package:rayahni/content/areas.dart';
import 'package:rayahni/content/strings.dart';
import 'package:rayahni/engine/models.dart';
import 'package:rayahni/main.dart';
import 'package:rayahni/services/reminders.dart';
import 'package:rayahni/services/store.dart';
import 'package:rayahni/services/voice.dart';
import 'package:rayahni/ui/onboarding.dart';
import 'package:rayahni/ui/session.dart';

class FakeReminders extends Reminders {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> reschedule({
    required Program? program,
    required ReminderSettings settings,
    required String lang,
  }) async {}
}

class SilentVoice extends Voice {
  @override
  Future<void> say(String text, String lang) async {}

  @override
  Future<void> stop() async {}
}

Future<AppState> start(WidgetTester tester, String lang) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState(
    store: MemoryStore(),
    reminders: FakeReminders(),
    voice: SilentVoice(),
  );
  await state.load(lang);
  await tester.pumpWidget(RayahniApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> tap(WidgetTester tester, String text) async {
  if (find.text(text).evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  final target = find.text(text).last;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> giveProgram(AppState state, Map<Area, int> pain) async {
  await state.accept();
  await state.setProfile(const Profile(age: 35));
  await state.startProgram(
    pain: pain,
    minutes: 5,
    weekdays: {1, 2, 3, 4, 5, 6, 7},
  );
}

void main() {
  for (final lang in ['ar', 'fr', 'en']) {
    testWidgets('first use leads to a program in $lang', (tester) async {
      final state = await start(tester, lang);
      await tap(tester, S.adultCheck.of(lang));
      await tap(tester, S.start.of(lang));
      await tap(tester, Area.neck.label.of(lang));
      await tap(tester, Area.lowerBack.label.of(lang));
      await tap(tester, S.next.of(lang));
      while (find.byType(SafetyScreen).evaluate().isNotEmpty) {
        await tap(tester, S.safetyNone.of(lang));
      }
      await tap(tester, S.next.of(lang));
      await tester.enterText(find.byType(TextFormField).first, '٣٥');
      await tap(tester, S.next.of(lang));
      await tap(tester, S.next.of(lang));
      await tap(tester, S.startProgram.of(lang));

      expect(state.profile?.age, 35);
      expect(state.program?.areas, {Area.neck, Area.lowerBack});
      expect(state.reminder.enabled, isTrue);
      expect(find.text(S.today.of(lang)), findsOneWidget);
    });
  }

  testWidgets('an emergency sign stops everything', (tester) async {
    final state = await start(tester, 'en');
    await state.accept();
    await tester.pumpAndSettle();
    await tap(tester, 'Knee');
    await tap(tester, S.next.en);
    await tap(tester, S.safetySome.en);
    expect(find.text(S.emergencyTitle.en), findsOneWidget);
    expect(find.text(S.doctorAgreed.en), findsNothing);
    await tap(tester, S.backToMap.en);
    expect(state.program, isNull);
  });

  testWidgets('the chest alone never leads to exercises', (tester) async {
    final state = await start(tester, 'en');
    await state.accept();
    await tester.pumpAndSettle();
    await tap(tester, 'Chest');
    await tap(tester, S.next.en);
    await tap(tester, S.safetyNone.en);
    expect(find.text(S.referralTitle.en), findsOneWidget);
    expect(find.text(S.next.en), findsNothing);
  });

  testWidgets('a full session ends with a rating that is saved', (
    tester,
  ) async {
    final state = await start(tester, 'en');
    await giveProgram(state, {Area.wrist: 5});
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.startSession.en));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SessionScreen), findsOneWidget);
    for (var i = 0; i < 400; i++) {
      await tester.pump(const Duration(seconds: 1));
      if (find.byType(SessionScreen).evaluate().isEmpty) break;
    }
    await tester.pumpAndSettle();
    await tap(tester, S.ok.en);
    await tap(tester, S.save.en);
    await tap(tester, S.done.en);
    expect(state.program!.results.single.seconds, greaterThan(60));
    expect(find.text(S.doneToday.en), findsOneWidget);
    await tap(tester, S.progress.en);
    expect(find.text(S.painTrend.en), findsOneWidget);
  });

  testWidgets('an exercise that hurts is not offered again', (tester) async {
    final state = await start(tester, 'en');
    await giveProgram(state, {Area.knee: 5});
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.startSession.en));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text(S.hurts.en));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(state.program!.avoided, hasLength(1));
    await tester.tap(find.text(S.endSession.en).last);
    await tester.pumpAndSettle();
  });

  testWidgets('two rises in pain stop the program', (tester) async {
    final state = await start(tester, 'en');
    await giveProgram(state, {Area.knee: 5});
    for (final p in [6, 7]) {
      await state.addResult(
        SessionResult(
          date: DateTime.now(),
          pain: {Area.knee: p},
          effort: Effort.ok,
          seconds: 300,
        ),
      );
    }
    await tester.pumpAndSettle();
    expect(find.text(S.stoppedTitle.en), findsOneWidget);
    expect(find.text(S.startSession.en), findsNothing);
  });

  testWidgets('settings work and data can be deleted', (tester) async {
    final state = await start(tester, 'fr');
    await giveProgram(state, {Area.neck: 5});
    await tester.pumpAndSettle();
    await tap(tester, S.settings.fr);
    await tap(tester, 'English');
    expect(state.lang, 'en');
    await tap(tester, S.deleteData.en);
    await tap(tester, S.delete.en);
    expect(state.program, isNull);
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}
