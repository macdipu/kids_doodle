import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/big_glyph.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/core/widgets/page_picture.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/item_hub/step_recorder.dart';

/// Step 1 (FR-TRC-01): the letter says its name; tapping the letter or a
/// picture word says it again. A picture word shows the coloring page it
/// names, fully coloured (ADR-056); without one, a speaker.
class MeetScreen extends ConsumerStatefulWidget {
  const MeetScreen({required this.cardId, super.key});

  final String cardId;

  @override
  ConsumerState<MeetScreen> createState() => _MeetScreenState();
}

class _MeetScreenState extends ConsumerState<MeetScreen> {
  final _clock = Stopwatch()..start();
  bool _greeted = false;

  void _greet(String text) {
    if (_greeted) return;
    _greeted = true;
    unawaited(ref.read(audioServiceProvider).speak(text));
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(contentRepositoryProvider).value;
    final card = repo?.card(widget.cardId);
    if (card != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _greet(card.display));
    }
    final words = repo?.pictureWords(widget.cardId) ?? const [];
    final audio = ref.read(audioServiceProvider);

    return Scaffold(
      body: GameScene(
        child: SafeArea(
          child: Stack(
            children: [
              if (card != null)
                Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          key: const Key('meet_glyph'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => unawaited(audio.speak(card.display)),
                          child: PopIn(
                            child: Bobbing(
                              child: CardFace(
                                card,
                                size: card.showsPicture
                                    ? (card.isWord ? 220 : 280)
                                    : 200,
                              ),
                            ),
                          ),
                        ),
                        // A word: its letters under the picture. A tap spells
                        // it ("C, A, T. Cat!").
                        if (card.isWord)
                          GestureDetector(
                            key: const Key('meet_word'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => unawaited(audio.speak(spell(card))),
                            child: PopIn(
                              delay: 200,
                              child: BigGlyph(card.display, size: 120),
                            ),
                          ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 24,
                          children: [
                            for (final w in words)
                              GameButton(
                                key: Key('word_${w.word}'),
                                width: 120,
                                height: 120,
                                color: GameColors.white,
                                onPressed: () => unawaited(audio.speak(w.word)),
                                child: PagePicture(
                                  w.picture,
                                  key: Key('word_picture_${w.word}'),
                                  size: 96,
                                  // No picture yet: a speaker, since a tap
                                  // still says the word.
                                  fallback: const Icon(
                                    Icons.volume_up_rounded,
                                    size: 64,
                                    color: GameColors.blue,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              Positioned(
                right: 16,
                bottom: 16,
                child: NextButton(
                  onPressed: () async {
                    await recordStepDone(
                      ref,
                      cardId: widget.cardId,
                      step: StepType.meet,
                      activity: ActivityType.meet,
                      durationSec: _clock.elapsed.inSeconds,
                    );
                    if (context.mounted) {
                      context.go(
                        afterStepRoute(ref, widget.cardId, StepType.meet),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What Meet says when a word is tapped: its letters one by one, then the
/// word ("C, A, T. Cat!").
String spell(ContentCard word) {
  final text = word.display;
  final name = text[0].toUpperCase() + text.substring(1).toLowerCase();
  return '${text.toUpperCase().split('').join(', ')}. $name!';
}
