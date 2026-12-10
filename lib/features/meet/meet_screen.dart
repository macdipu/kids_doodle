import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/features/item_hub/step_recorder.dart';

/// Step 1 (FR-TRC-01): the letter says its name; tapping the letter or a
/// picture word says it again. Picture art is a placeholder until the image
/// pack exists.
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
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: Stack(
          children: [
            if (card != null)
              Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkResponse(
                        key: const Key('meet_glyph'),
                        onTap: () => unawaited(audio.speak(card.display)),
                        child: Text(
                          card.display,
                          style: const TextStyle(
                            fontSize: 200,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 24,
                        children: [
                          for (final w in words)
                            InkResponse(
                              key: Key('word_${w.word}'),
                              onTap: () => unawaited(audio.speak(w.word)),
                              child: Container(
                                width: 112,
                                height: 112,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                // Placeholder until picture-word art exists.
                                child: const Icon(
                                  Icons.image_rounded,
                                  size: 64,
                                  color: Color(0xFFBDBDBD),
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
                  if (context.mounted) context.go('/card/${widget.cardId}');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
