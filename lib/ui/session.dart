import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../content/exercises.dart';
import '../content/strings.dart';
import '../engine/engine.dart';
import 'common.dart';
import 'exercise_image.dart';
import 'rating.dart';

/// Plays a session: a short preparation, then a timer for each exercise.
class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.items, this.gentle = false});

  final List<SessionItem> items;
  final bool gentle;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late final _items = [...widget.items];
  late Timer _timer;
  int _index = 0;
  int _elapsed = 0;
  int _trained = 0;
  bool _paused = false;

  SessionItem get _item => _items[_index];
  bool get _preparing => _elapsed < SessionItem.prepareSeconds;
  int get _worked => _elapsed - SessionItem.prepareSeconds;
  bool get _secondSide =>
      _item.sides == 2 && !_preparing && _worked >= _item.secondsPerSide;

  @override
  void initState() {
    super.initState();
    _wakelock(on: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
  }

  @override
  void dispose() {
    _timer.cancel();
    _wakelock(on: false);
    super.dispose();
  }

  void _wakelock({required bool on}) =>
      WakelockPlus.toggle(enable: on).catchError((Object _) {});

  void _say(String text) {
    final app = AppScope.read(context);
    if (app.voiceOn) app.voice.say(text, app.lang);
  }

  void _announce() {
    final lang = AppScope.read(context).lang;
    final e = _item.exercise;
    _say('${e.name.of(lang)}. ${e.how.of(lang)}');
  }

  void _tick() {
    if (_paused) return;
    setState(() {
      if (!_preparing) _trained++;
      _elapsed++;
    });
    if (_item.sides == 2 && _worked == _item.secondsPerSide) {
      _say(S.otherSide.of(AppScope.read(context).lang));
    }
    if (_worked >= _item.seconds) _go(1);
  }

  void _go(int step) {
    final next = _index + step;
    if (next < 0) return;
    if (next >= _items.length) {
      _finish();
      return;
    }
    setState(() {
      _index = next;
      _elapsed = 0;
    });
    _announce();
  }

  void _finish() {
    _timer.cancel();
    AppScope.read(context).voice.stop();
    if (_trained == 0) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RatingScreen(seconds: _trained, gentle: widget.gentle),
      ),
    );
  }

  Future<void> _confirmEnd() async {
    setState(() => _paused = true);
    final end = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr(S.endAsk)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr(S.keepGoing)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr(S.endSession)),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (end ?? false) {
      _finish();
    } else {
      setState(() => _paused = false);
    }
  }

  Future<void> _why() async {
    setState(() => _paused = true);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => WhySheet(_item),
    );
    if (mounted) setState(() => _paused = false);
  }

  Future<void> _hurts() async {
    setState(() => _paused = true);
    final app = AppScope.read(context);
    app.voice.stop();
    final hurt = _item.exercise;
    await app.avoidExercise(hurt.id);
    if (!mounted) return;
    final Exercise? lighter = Engine.lighterAlternative(
      hurt,
      app.profile!,
      app.program!,
      _items.map((i) => i.exercise.id).toSet(),
    );
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Text(
                context.tr(S.hurtsTitle),
                style: context.text.titleLarge?.copyWith(
                  color: AppColors.danger,
                ),
              ),
              Text(context.tr(S.hurtsBody), textAlign: TextAlign.center),
              if (lighter != null)
                FilledButton(
                  onPressed: () => Navigator.pop(context, 'swap'),
                  child: Text(context.tr(S.replaceLighter)),
                ),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, 'skip'),
                child: Text(context.tr(S.skipExercise)),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                ),
                onPressed: () => Navigator.pop(context, 'end'),
                child: Text(context.tr(S.endSession)),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _paused = false);
    switch (choice) {
      case 'swap':
        setState(() {
          _items[_index] = Engine.dose(lighter!, 1);
          _elapsed = 0;
        });
        _announce();
      case 'skip':
        _go(1);
      case _:
        _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _item.exercise;
    final left = _preparing
        ? SessionItem.prepareSeconds - _elapsed
        : _item.seconds - _worked;
    final status = _preparing
        ? S.getReady
        : _secondSide
        ? S.otherSide
        : null;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmEnd();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: context.tr(S.endSession),
            icon: const Icon(Icons.close),
            onPressed: _confirmEnd,
          ),
          title: Text(
            '${_index + 1} / ${_items.length}',
            textDirection: TextDirection.ltr,
          ),
          actions: [
            IconButton(
              tooltip: context.tr(S.voice),
              icon: Icon(
                context.app.voiceOn ? Icons.volume_up : Icons.volume_off,
              ),
              onPressed: () {
                final app = AppScope.read(context);
                app.setVoice(on: !app.voiceOn);
                app.voice.stop();
              },
            ),
          ],
        ),
        body: PageBody(
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: context.tr(S.back),
                  iconSize: 32,
                  onPressed: _index == 0 ? null : () => _go(-1),
                  icon: const Icon(Icons.skip_previous),
                ),
                IconButton.filled(
                  tooltip: context.tr(_paused ? S.resume : S.pause),
                  iconSize: 44,
                  onPressed: () => setState(() => _paused = !_paused),
                  icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
                ),
                IconButton(
                  tooltip: context.tr(S.next),
                  iconSize: 32,
                  onPressed: () => _go(1),
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _why,
                    child: Text(
                      context.tr(S.whyThis),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    onPressed: _hurts,
                    child: Text(context.tr(S.hurts)),
                  ),
                ),
              ],
            ),
          ],
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: ExerciseImage(e, key: ValueKey(e.id)),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              context.tr(e.name),
              textAlign: TextAlign.center,
              style: context.text.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              doseText(context, _item),
              textAlign: TextAlign.center,
              style: context.text.titleMedium?.copyWith(color: AppColors.teal),
            ),
            const SizedBox(height: 4),
            Text(
              '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}',
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: context.text.displayMedium?.copyWith(
                color: _preparing ? AppColors.coral : null,
              ),
            ),
            SizedBox(
              height: 28,
              child: status == null
                  ? null
                  : Text(
                      context.tr(status),
                      textAlign: TextAlign.center,
                      style: context.text.titleMedium?.copyWith(
                        color: AppColors.coral,
                      ),
                    ),
            ),
            Text(
              context.tr(e.how),
              textAlign: TextAlign.center,
              style: context.text.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

/// "3 sets · 10 reps · hold for 5 s · each side"
String doseText(BuildContext context, SessionItem i) => [
  if (i.sets > 1) context.tr(S.setsOf(i.sets)),
  context.tr(S.repsOf(i.reps)),
  if (i.exercise.holdSeconds > 0)
    '${context.tr(S.hold)} ${context.tr(S.secondsOf(i.exercise.holdSeconds))}',
  if (i.exercise.perSide) context.tr(S.eachSide),
].join(' · ');

/// Why the exercise was chosen, with its health source.
class WhySheet extends StatelessWidget {
  const WhySheet(this.item, {super.key});

  final SessionItem item;

  @override
  Widget build(BuildContext context) {
    final e = item.exercise;
    final areas = e.areas.intersection(context.app.program?.areas ?? const {});
    final reduced = item.reps < e.reps || item.sets < e.sets;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Text(context.tr(S.whyThis), style: context.text.titleLarge),
            Text(context.tr(e.why), style: context.text.bodyLarge),
            if (areas.isNotEmpty)
              Text(
                '${context.tr(S.whyArea)}: '
                '${areas.map((a) => context.tr(a.label)).join(' · ')}',
              ),
            if (!e.doseFromSource)
              Text(context.tr(S.lowDose))
            else if (reduced)
              Text(context.tr(S.reducedDose)),
            SourceLink(
              '${context.tr(S.source)}: \u2068${e.sourceName}\u2069',
              e.source,
            ),
          ],
        ),
      ),
    );
  }
}
