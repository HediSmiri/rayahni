import 'package:material_ui/material_ui.dart';

import '../content/areas.dart';
import '../content/strings.dart';
import 'common.dart';

class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final program = context.app.program!;
    final results = program.results;
    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(context.tr(S.noData), textAlign: TextAlign.center),
        ),
      );
    }
    final minutes = results.fold(0, (t, r) => t + r.seconds) / 60;
    return PageBody(
      children: [
        Row(
          spacing: 10,
          children: [
            _tile(
              context,
              '${results.where((r) => !r.gentle).length}'
              ' / ${program.plannedSessions}',
              context.tr(S.sessionsDone),
            ),
            _tile(context, '${minutes.round()}', context.tr(S.totalMinutes)),
          ],
        ),
        SectionTitle(context.tr(S.painTrend)),
        for (final a in program.areas)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TrendCard(
              area: a,
              values: [
                program.startPain[a]!,
                for (final r in results) ?r.pain[a],
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text(context.tr(S.noGuilt), textAlign: TextAlign.center),
      ],
    );
  }

  Widget _tile(BuildContext context, String value, String label) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              textDirection: TextDirection.ltr,
              style: context.text.headlineMedium?.copyWith(
                color: AppColors.teal,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.area, required this.values});

  final Area area;
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final label = context.tr(area.label);
    final start = '${context.tr(S.painStart)} ${values.first}';
    final now = '${context.tr(S.painNow)} ${values.last}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Semantics(
          label: '$label, $start, $now',
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.titleMedium),
                const SizedBox(height: 10),
                SizedBox(
                  height: 90,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _TrendPainter(
                      values,
                      rtl: Directionality.of(context) == TextDirection.rtl,
                      labelStyle: context.text.bodySmall!,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text(start), Text(now)],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pain on a fixed 0 to 10 scale. Time runs in the reading direction.
class _TrendPainter extends CustomPainter {
  _TrendPainter(this.values, {required this.rtl, required this.labelStyle});

  final List<int> values;
  final bool rtl;
  final TextStyle labelStyle;

  static const _gutter = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = const Color(0xFFE4E1DA);
    final width = size.width - _gutter - 6;
    double y(num v) => 5 + (size.height - 10) * (1 - v / 10);
    double x(double t) => rtl ? 6 + width * (1 - t) : _gutter + width * t;

    for (final v in [0, 5, 10]) {
      canvas.drawLine(Offset(x(0), y(v)), Offset(x(1), y(v)), grid);
      final text = TextPainter(
        text: TextSpan(text: '$v', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset(
          rtl ? size.width - text.width : 0,
          (y(v) - text.height / 2).clamp(-4, size.height - text.height + 4),
        ),
      );
    }

    final points = [
      for (final (i, v) in values.indexed)
        Offset(x(values.length == 1 ? 0 : i / (values.length - 1)), y(v)),
    ];
    final line = Paint()
      ..color = AppColors.teal
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Path()..addPolygon(points, false), line);
    canvas.drawCircle(points.last, 4.5, Paint()..color = AppColors.teal);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.values.length != values.length || old.rtl != rtl;
}
