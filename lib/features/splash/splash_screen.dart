import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/mascot.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/features/profile_select/start_play.dart';

/// Toys floating around the play button: (icon, colour, x, y, size).
const List<(IconData, Color, double, double, double)> _toys = [
  (Icons.star_rounded, GameColors.yellow, -0.62, -0.55, 72.0),
  (Icons.brush_rounded, GameColors.pink, 0.4, -0.45, 64.0),
  (Icons.palette_rounded, GameColors.purple, -0.7, 0.35, 68.0),
  (Icons.extension_rounded, GameColors.blue, 0.68, 0.38, 64.0),
  (Icons.favorite_rounded, GameColors.red, -0.25, -0.8, 48.0),
  (Icons.change_history_rounded, GameColors.teal, 0.3, -0.78, 52.0),
];

/// FR-ONB-01: one large "play" button, icon only (no text for children).
/// Profiles are optional: see [startPlay].
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: GameScene(
        child: SafeArea(
          child: Stack(
            children: [
              for (final (i, (icon, color, x, y, size)) in _toys.indexed)
                Align(
                  alignment: Alignment(x, y),
                  child: PopIn(
                    delay: 120 * i,
                    child: Bobbing(
                      phase: i / _toys.length,
                      amplitude: 10,
                      child: Icon(
                        icon,
                        size: size,
                        color: color,
                        shadows: [
                          Shadow(
                            color: GameColors.darken(color),
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Align(
                alignment: const Alignment(0, 0.82),
                child: PopIn(
                  delay: 500,
                  child: Mascot(
                    key: const Key('mascot'),
                    size: 150,
                    onTap: () => unawaited(
                      ref.read(audioServiceProvider).speak("Let's play!"),
                    ),
                  ),
                ),
              ),
              Center(
                child: PopIn(
                  child: Bobbing(
                    amplitude: 0,
                    scale: 0.07,
                    period: const Duration(milliseconds: 1300),
                    child: GameButton(
                      key: const Key('splash_play'),
                      circle: true,
                      width: 180,
                      height: 180,
                      color: GameColors.green,
                      icon: Icons.play_arrow_rounded,
                      iconSize: 120,
                      semanticLabel: 'play',
                      onPressed: () async {
                        // The tap is the gesture browsers need before audio
                        // plays; unlocking runs on its own (FR-ONB-01).
                        unawaited(ref.read(audioUnlockProvider).unlock());
                        final route = await startPlay(ref);
                        if (context.mounted) context.go(route);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
