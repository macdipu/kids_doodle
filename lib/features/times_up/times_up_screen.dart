import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/grown_ups_icon.dart';
import 'package:smart_kids_doodle/core/widgets/mascot.dart';

/// Calm end-of-play screen (FR-PAR-04). Icons only: a sleeping moon, a
/// button to switch child and the lock that opens the Parent Zone, where a
/// grown-up can change the limit.
class TimesUpScreen extends ConsumerStatefulWidget {
  const TimesUpScreen({super.key});

  @override
  ConsumerState<TimesUpScreen> createState() => _TimesUpScreenState();
}

class _TimesUpScreenState extends ConsumerState<TimesUpScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(voiceProvider).line('prompt.time_to_rest'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameScene(
        kind: SceneKind.night,
        child: SafeArea(
          child: Stack(
            children: [
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bedtime_rounded,
                      key: Key('times_up_moon'),
                      size: 120,
                      color: Color(0xFFFFF59D),
                    ),
                    SizedBox(height: 8),
                    Mascot(size: 170, mood: MascotMood.sleepy),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                bottom: 16,
                child: GameButton(
                  key: const Key('times_up_switch'),
                  color: GameColors.purple,
                  icon: Icons.people_rounded,
                  onPressed: () => context.go('/profiles'),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: GameButton(
                  key: const Key('times_up_grownups'),
                  color: GameColors.purple,
                  icon: grownUpsIcon,
                  onPressed: () => context.go('/gate?next=%2Fparent'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
