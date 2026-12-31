import 'package:material_ui/material_ui.dart';

import '../content/areas.dart';
import '../content/strings.dart';
import 'common.dart';

/// A tappable spot on the drawing, in a 200 by 420 space.
typedef _Spot = ({Area area, Offset center, double rx, double ry});

_Spot _s(Area a, double x, double y, double rx, double ry) =>
    (area: a, center: Offset(x, y), rx: rx, ry: ry);

final _shared = [
  _s(Area.neck, 100, 69, 13, 11),
  _s(Area.shoulder, 62, 96, 17, 15),
  _s(Area.shoulder, 138, 96, 17, 15),
  _s(Area.elbow, 45, 156, 13, 15),
  _s(Area.elbow, 155, 156, 13, 15),
  _s(Area.wrist, 34, 220, 14, 19),
  _s(Area.wrist, 166, 220, 14, 19),
  _s(Area.knee, 81, 302, 16, 18),
  _s(Area.knee, 119, 302, 16, 18),
  _s(Area.ankle, 79, 390, 15, 18),
  _s(Area.ankle, 121, 390, 15, 18),
];

final _frontSpots = [
  _s(Area.head, 100, 33, 22, 25),
  _s(Area.chest, 100, 110, 23, 21),
  _s(Area.abdomen, 100, 163, 26, 26),
  _s(Area.hip, 72, 212, 16, 16),
  _s(Area.hip, 128, 212, 16, 16),
  ..._shared,
];

final _backSpots = [
  _s(Area.head, 100, 33, 22, 25),
  _s(Area.upperBack, 100, 115, 25, 27),
  _s(Area.lowerBack, 100, 170, 27, 22),
  _s(Area.hip, 79, 214, 18, 17),
  _s(Area.hip, 121, 214, 18, 17),
  ..._shared,
];

/// Front and back of the body. Tapping a spot selects its area on both.
class BodyMap extends StatelessWidget {
  const BodyMap({super.key, required this.selected, required this.onToggle});

  final Set<Area> selected;
  final ValueChanged<Area> onToggle;

  @override
  Widget build(BuildContext context) => Directionality(
    // The body keeps its sides whatever the direction of the text.
    textDirection: TextDirection.ltr,
    child: Row(
      children: [
        _figure(context, _frontSpots, context.tr(S.front)),
        _figure(context, _backSpots, context.tr(S.backView)),
      ],
    ),
  );

  Widget _figure(BuildContext context, List<_Spot> spots, String label) =>
      Expanded(
        child: Column(
          children: [
            Text(label, style: context.text.labelLarge),
            const SizedBox(height: 6),
            AspectRatio(
              aspectRatio: 200 / 420,
              child: LayoutBuilder(
                builder: (_, box) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) {
                    final area = _hit(
                      spots,
                      d.localPosition * (200 / box.maxWidth),
                    );
                    if (area != null) onToggle(area);
                  },
                  // The chips under the drawing serve screen readers.
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _BodyPainter(spots, {...selected}),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  static Area? _hit(List<_Spot> spots, Offset p) {
    _Spot? best;
    var bestDistance = 1.6;
    for (final s in spots) {
      final d = Offset(
        (p.dx - s.center.dx) / s.rx,
        (p.dy - s.center.dy) / s.ry,
      ).distance;
      if (d < bestDistance) {
        best = s;
        bestDistance = d;
      }
    }
    return best?.area;
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter(this.spots, this.selected);

  final List<_Spot> spots;
  final Set<Area> selected;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    final skin = Paint()
      ..color = AppColors.body
      ..strokeCap = StrokeCap.round;
    void limb(double x1, double y1, double x2, double y2, double w) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), skin..strokeWidth = w);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 33), width: 44, height: 54),
      skin,
    );
    limb(100, 56, 100, 80, 22);
    canvas.drawPath(
      Path()
        ..moveTo(60, 82)
        ..quadraticBezierTo(100, 72, 140, 82)
        ..quadraticBezierTo(136, 130, 128, 160)
        ..quadraticBezierTo(132, 195, 142, 218)
        ..lineTo(134, 236)
        ..lineTo(66, 236)
        ..lineTo(58, 218)
        ..quadraticBezierTo(68, 195, 72, 160)
        ..quadraticBezierTo(64, 130, 60, 82)
        ..close(),
      skin,
    );
    for (final m in [1.0, -1.0]) {
      double x(double dx) => 100 + m * dx;
      limb(x(38), 96, x(55), 156, 24);
      limb(x(55), 156, x(65), 212, 18);
      limb(x(65), 212, x(67), 232, 17);
      limb(x(21), 222, x(19), 302, 36);
      limb(x(19), 302, x(20), 388, 24);
      limb(x(20), 398, x(28), 404, 16);
    }

    final idle = Paint()..color = AppColors.teal.withValues(alpha: 0.22);
    final on = Paint()..color = AppColors.coral.withValues(alpha: 0.85);
    final ring = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final s in spots) {
      final chosen = selected.contains(s.area);
      final rect = Rect.fromCenter(
        center: s.center,
        width: s.rx * (chosen ? 2 : 1.3),
        height: s.ry * (chosen ? 2 : 1.3),
      );
      canvas.drawOval(rect, chosen ? on : idle);
      if (chosen) canvas.drawOval(rect, ring);
    }
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.selected.length != selected.length ||
      !old.selected.containsAll(selected);
}
