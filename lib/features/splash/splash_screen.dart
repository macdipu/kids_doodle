import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/crayon_logo.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/features/profile_select/start_play.dart';

/// FR-ONB-01: the app's logo plays in (the app icon's crayons spring up and
/// draw their scribble), then one large "play" button, icon only (no text
/// for children). Profiles are optional: see [startPlay].
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void hello() => unawaited(ref.read(voiceProvider).line('prompt.lets_play'));

    final play = PopIn(
      delay: 700,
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
            // The tap is the gesture browsers need before audio plays;
            // unlocking runs on its own (FR-ONB-01).
            unawaited(ref.read(audioUnlockProvider).unlock());
            final route = await startPlay(ref);
            if (context.mounted) context.go(route);
          },
        ),
      ),
    );

    return Scaffold(
      body: GameScene(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth > box.maxHeight;
              // The logo takes what the play button leaves, up to 300.
              final logo = math
                  .min(
                    300,
                    wide
                        ? math.min(box.maxHeight - 48, box.maxWidth - 180 - 96)
                        : math.min(box.maxWidth - 48, box.maxHeight - 180 - 96),
                  )
                  .toDouble();
              final children = [
                CrayonLogo(
                  key: const Key('splash_logo'),
                  size: logo,
                  onTap: hello,
                ),
                SizedBox(width: wide ? 48 : 0, height: wide ? 0 : 40),
                play,
              ];
              return Center(
                child: wide
                    ? Row(mainAxisSize: MainAxisSize.min, children: children)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: children,
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}
