import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';

/// Icon-only confirmation (green tick / red cross) so a child who cannot read
/// can answer it. Resolves to true for the tick.
Future<bool> confirmWithPicture(BuildContext context, IconData question) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(36),
        side: const BorderSide(color: GameColors.orange, width: 6),
      ),
      child: PopIn(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(question, size: 104, color: GameColors.ink),
              const SizedBox(height: 24),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GameButton(
                    key: const Key('confirm_no'),
                    width: 104,
                    height: 88,
                    color: GameColors.red,
                    icon: Icons.close_rounded,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  const SizedBox(width: 24),
                  GameButton(
                    key: const Key('confirm_yes'),
                    width: 104,
                    height: 88,
                    color: GameColors.green,
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return ok ?? false;
}
