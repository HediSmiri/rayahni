// Renders the real screens: English to docs/images/ for the README, Arabic and
// French to build/screenshots/. Run with:
//   flutter test tool/screenshots_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rayahni/app_state.dart';
import 'package:rayahni/content/areas.dart';
import 'package:rayahni/content/strings.dart';
import 'package:rayahni/engine/models.dart';
import 'package:rayahni/main.dart';
import 'package:rayahni/services/store.dart';

import '../test/app_test.dart' show FakeReminders, SilentVoice, tap;

const _shot = Key('shot');

Future<void> _loadFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in family['fonts'] as List) {
      loader.addFont(rootBundle.load((font as Map)['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> _save(WidgetTester tester, String name) async {
  // Animated drawings need real time to decode and a frame to appear.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final folder = name.startsWith('en-') ? 'docs/images' : 'build/screenshots';
    final file = File('$folder/$name.png')..createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_loadFonts);

  for (final lang in ['ar', 'fr', 'en']) {
    testWidgets('screens in $lang', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final state = AppState(
        store: MemoryStore(),
        reminders: FakeReminders(),
        voice: SilentVoice(),
      );
      await state.load(lang);
      await tester.pumpWidget(
        RepaintBoundary(
          key: _shot,
          child: RayahniApp(state: state),
        ),
      );
      await state.accept();
      await tester.pumpAndSettle();
      await tap(tester, Area.neck.label.of(lang));
      await tap(tester, Area.shoulder.label.of(lang));
      await _save(tester, '$lang-body-map');
      await tap(tester, S.next.of(lang));
      await _save(tester, '$lang-safety');

      // Sample data. Only areas whose drawings are all our own.
      await state.setProfile(const Profile(age: 35));
      await state.startProgram(
        pain: {Area.neck: 6, Area.shoulder: 5},
        minutes: 10,
        weekdays: {1, 2, 3, 4, 5, 6, 7},
      );
      final now = DateTime.now();
      for (final (i, p) in [(6, 5), (5, 5), (5, 4), (4, 4), (3, 3)].indexed) {
        await state.addResult(
          SessionResult(
            date: DateTime(now.year, now.month, now.day - 5 + i),
            pain: {Area.neck: p.$1, Area.shoulder: p.$2},
            effort: Effort.ok,
            seconds: 540,
          ),
        );
      }
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .popUntil((r) => r.isFirst);
      await tester.pumpAndSettle();
      await _save(tester, '$lang-today');
      await tap(tester, S.progress.of(lang));
      await _save(tester, '$lang-progress');
      await tap(tester, S.today.of(lang));
      await tester.tap(find.text(S.startSession.of(lang)));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      // The second exercise shows a full-body drawing.
      await tester.tap(find.byIcon(Icons.skip_next));
      for (var i = 0; i < 14; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await _save(tester, '$lang-session');
      await tester.tap(find.text(S.whyThis.of(lang)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await _save(tester, '$lang-why');
      await tester.pumpWidget(const SizedBox());
    });
  }
}
