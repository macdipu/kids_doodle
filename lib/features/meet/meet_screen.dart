import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/voice.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/phrasebook.dart';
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

  /// The next tap on a picture card plays its recorded sound.
  bool _soundNext = true;

  /// Says the card on entry. A card with picture words names the first one
  /// and invites a tap ("A! A is for Apple. Tap the pictures!",
  /// `prompt.meet`, UX audit minor 18); any other card, or words only in
  /// another language than the line, says its name.
  void _greet() {
    if (_greeted) return;
    _greeted = true;
    final voice = ref.read(voiceProvider);
    final (words, wordsLanguage) = voice.book.pictureWords(widget.cardId);
    final line = words.isEmpty
        ? null
        : voice.book.line(
            'prompt.meet',
            args: {
              'name': voice.book.cardName(widget.cardId),
              'word': words.first.word,
            },
          );
    if (line != null && line.language == wordsLanguage) {
      unawaited(voice.say(line));
    } else {
      unawaited(voice.card(widget.cardId));
    }
  }

  /// A tap on the card. A picture card whose pack ships its `sounds` clip
  /// (an animal's call) plays it and its name in turn, starting with the
  /// sound, since the greeting said the name (ADR-063); any other card,
  /// or one without the clip, says its name, recorded or spoken.
  Future<void> _tapCard(Voice voice, ContentCard card) async {
    if (card.isPicture) {
      final sound = voice.book.soundClip(card.id);
      final playSound = _soundNext;
      _soundNext = !_soundNext;
      // No await when there is surely no clip, so the name is said at once.
      if (playSound && voice.mayPlay(sound) && await voice.clip(sound)) {
        return;
      }
    }
    await voice.card(card.id);
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(contentRepositoryProvider).value;
    final card = repo?.card(widget.cardId);
    if (card != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _greet());
    }
    final voice = ref.read(voiceProvider);
    // Picture words in the child's voice language, or English (FR-LOC-01).
    final (words, wordsLanguage) = voice.book.pictureWords(widget.cardId);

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
                          onTap: () => unawaited(_tapCard(voice, card)),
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
                            onTap: () =>
                                unawaited(voice.say(spell(voice.book, card))),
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
                                // Its recorded `audio` when the pack ships
                                // it, else spoken (ADR-063).
                                onPressed: () => unawaited(
                                  voice.clipOr(
                                    w.audio,
                                    Phrase(w.word, wordsLanguage),
                                  ),
                                ),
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
/// word ("C, A, T. Cat!"), from the `prompt.spell` line of the child's
/// voice language.
Phrase? spell(Phrasebook book, ContentCard word) {
  final letters = word.letters.isEmpty
      ? word.display.split('')
      : [for (final id in word.letters) book.cardName(id)];
  var name = book.cardName(word.id);
  // An all-capitals display ("CAT") is read as a word, not spelled.
  if (name.length > 1 && name == name.toUpperCase()) {
    name = name[0] + name.substring(1).toLowerCase();
  }
  return book.line(
    'prompt.spell',
    args: {'letters': letters.join(', '), 'word': name},
  );
}
