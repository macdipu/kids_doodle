import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';

/// How a step went, under its button: three stars for a scored step; for
/// Meet and Watch, which cannot be done better, a green tick once done and
/// an empty ring before (ADR-072), so a finished step never looks like a
/// poor 1-of-3 result.
class StepMeter extends StatelessWidget {
  const StepMeter({
    required this.step,
    required this.stars,
    this.size = 24,
    super.key,
  });

  final StepType step;
  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (step.isScored) return StarMeter(stars: stars, size: size);
    final done = stars > 0;
    return SizedBox(
      key: Key(done ? 'step_meter_done' : 'step_meter_todo'),
      width: size * 3,
      height: size,
      child: Center(
        child: Container(
          width: size * 0.9,
          height: size * 0.9,
          decoration: BoxDecoration(
            color: done ? GameColors.green : null,
            shape: BoxShape.circle,
            border: Border.all(
              color: done ? GameColors.white : const Color(0xFFFFB300),
              width: 2,
            ),
          ),
          child: done
              ? Icon(
                  Icons.check_rounded,
                  size: size * 0.7,
                  color: GameColors.white,
                )
              : null,
        ),
      ),
    );
  }
}
