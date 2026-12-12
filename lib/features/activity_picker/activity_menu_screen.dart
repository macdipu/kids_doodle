import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';

/// Accessibility labels of the activities. What a child hears (so one who
/// cannot read knows what a button does) comes from the voice pack
/// (`activity.<step>`, FR-LOC-01).
const activityNames = <StepType, String>{
  StepType.meet: 'Say hello',
  StepType.watch: 'Watch',
  StepType.dotTrace: 'Follow the dots',
  StepType.freeTrace: 'Write it',
  StepType.color: 'Color',
  StepType.play: 'Play',
};

/// Activity-first journey: the child picks what to do (trace, color,
/// play...) and then which letter. The letter-first hub stays as the other
/// way in. Every activity is open here; locks only apply in the hub.
class ActivityMenuScreen extends ConsumerStatefulWidget {
  const ActivityMenuScreen({super.key});

  @override
  ConsumerState<ActivityMenuScreen> createState() => _ActivityMenuScreenState();
}

class _ActivityMenuScreenState extends ConsumerState<ActivityMenuScreen> {
  /// Says what to do on entry (UX audit minor 11, ADR-069).
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(voiceProvider).line('prompt.activities'));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final voice = ref.read(voiceProvider);
    return Scaffold(
      body: GameScene(
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 96, 16, 24),
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final (i, step)
                          in StepType.values
                              .where(ref.watch(ageRulesProvider).allowsStep)
                              .indexed)
                        PopIn(
                          delay: 80 * i,
                          child: GameButton(
                            key: Key('activity_${step.name}'),
                            width: 128,
                            height: 128,
                            iconSize: 72,
                            color: stepIcons[step]!.$2,
                            icon: stepIcons[step]!.$1,
                            semanticLabel: activityNames[step],
                            onPressed: () {
                              unawaited(voice.line('activity.${step.name}'));
                              unawaited(
                                context.push('/activities/${step.name}'),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
            ],
          ),
        ),
      ),
    );
  }
}
