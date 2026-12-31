import 'package:material_ui/material_ui.dart';

import '../content/strings.dart';
import '../content/tr.dart';
import '../engine/models.dart';
import 'common.dart';

/// Pain and difficulty after a session, then what changes next.
class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key, required this.seconds, required this.gentle});

  final int seconds;
  final bool gentle;

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  late final _pain = {...AppScope.read(context).program!.currentPain};
  Effort? _effort;

  Future<void> _save() async {
    final app = AppScope.read(context);
    final before = app.program!;
    final navigator = Navigator.of(context);
    await app.addResult(
      SessionResult(
        date: DateTime.now(),
        pain: _pain,
        effort: _effort!,
        seconds: widget.seconds,
        gentle: widget.gentle,
      ),
    );
    final after = app.program!;
    if (!mounted) return;
    if (!after.stopped && !after.finished) {
      final message = after.rises > 0
          ? S.resultPain
          : _effort == Effort.hard
          ? S.resultDown
          : after.level > before.level
          ? S.resultUp
          : S.resultSame;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle_outline, size: 40),
          title: Text(context.tr(S.doneToday)),
          content: Text(context.tr(message)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.tr(S.done)),
            ),
          ],
        ),
      );
    }
    navigator.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(context.tr(S.rateTitle)),
      ),
      body: PageBody(
        actions: [
          FilledButton(
            onPressed: _effort == null ? null : _save,
            child: Text(context.tr(S.save)),
          ),
        ],
        children: [
          SectionTitle(context.tr(S.rateEffort)),
          SegmentedButton<Effort>(
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            segments: [
              for (final (Effort e, Tr t) in [
                (Effort.easy, S.easy),
                (Effort.ok, S.ok),
                (Effort.hard, S.hard),
              ])
                ButtonSegment(value: e, label: Text(context.tr(t))),
            ],
            selected: {?_effort},
            onSelectionChanged: (s) => setState(() => _effort = s.firstOrNull),
          ),
          SectionTitle(context.tr(S.ratePain)),
          for (final a in _pain.keys)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PainSlider(
                label: context.tr(a.label),
                value: _pain[a]!,
                onChanged: (v) => setState(() => _pain[a] = v),
              ),
            ),
        ],
      ),
    ),
  );
}
