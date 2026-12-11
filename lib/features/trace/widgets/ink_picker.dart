import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/trace_ink.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/features/trace/widgets/ink_swatch.dart';

/// The open ink picker (FR-TRC-09): a dimmed screen with one big round
/// button per trace ink, each showing a stroke of that ink. The current ink
/// sits on a yellow button. Tapping the dimmed area closes it unchanged.
class InkPicker extends StatelessWidget {
  const InkPicker({
    required this.current,
    required this.onPick,
    required this.onClose,
    super.key,
  });

  final BrushType current;
  final ValueChanged<BrushType> onPick;
  final VoidCallback onClose;

  /// Swatch button size; above the 72 dp primary target.
  static const buttonSize = 88.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('ink_picker'),
      behavior: HitTestBehavior.opaque,
      onTap: onClose,
      child: ColoredBox(
        color: const Color(0x66000000),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final ink in traceInks)
                  GameButton(
                    key: Key('ink_${ink.name}'),
                    circle: true,
                    width: buttonSize,
                    height: buttonSize,
                    color: ink == current
                        ? GameColors.yellow
                        : GameColors.white,
                    semanticLabel: ink.name,
                    onPressed: () => onPick(ink),
                    child: InkSwatch(ink: ink, size: buttonSize * 0.66),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
