import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../content/exercises.dart';
import 'common.dart';

/// An animated drawing, or two stills shown in turn.
class ExerciseImage extends StatefulWidget {
  const ExerciseImage(this.exercise, {super.key});

  final Exercise exercise;

  @override
  State<ExerciseImage> createState() => _ExerciseImageState();
}

class _ExerciseImageState extends State<ExerciseImage> {
  Timer? _timer;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    if (widget.exercise.images.length > 1) {
      _timer = Timer.periodic(
        const Duration(milliseconds: 1600),
        (_) => setState(() => _frame++),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.exercise.images;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 1,
        child: Image.asset(
          images[_frame % images.length],
          gaplessPlayback: true,
          fit: BoxFit.cover,
          semanticLabel: context.tr(widget.exercise.name),
          errorBuilder: (_, _, _) => const ColoredBox(
            color: AppColors.body,
            child: Icon(Icons.fitness_center, size: 72),
          ),
        ),
      ),
    );
  }
}

/// A small still picture for lists.
class ExerciseThumb extends StatelessWidget {
  const ExerciseThumb(this.exercise, {super.key});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Image.asset(
      exercise.thumbnail,
      width: 56,
      height: 56,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const Icon(Icons.fitness_center, size: 40),
    ),
  );
}
