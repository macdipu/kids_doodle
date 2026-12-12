import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/phrasebook.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';
import 'package:smart_kids_doodle/core/games/balloon_pop.dart';
import 'package:smart_kids_doodle/core/games/bubble_count.dart';
import 'package:smart_kids_doodle/core/games/dot_to_dot.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';
import 'package:smart_kids_doodle/core/games/game_session.dart';
import 'package:smart_kids_doodle/core/games/idle_prompter.dart';
import 'package:smart_kids_doodle/core/games/memory_cards.dart';
import 'package:smart_kids_doodle/core/games/sound_safari.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';
import 'package:smart_kids_doodle/core/progress/age_rules.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/features/game_host/game_state.dart';
import 'package:smart_kids_doodle/features/reward/save_completion.dart';

part 'game_host_controller.g.dart';

/// What the board should animate after a drop.
class DropEvent {
  const DropEvent({
    required this.seq,
    required this.kind,
    required this.pieceId,
    required this.from,
    this.targetId,
  });

  final int seq;
  final DropKind kind;
  final String pieceId;

  /// Where the piece was released (it animates home from here).
  final Offset from;
  final String? targetId;
}

/// A showing of the demo hand. [seq] changes with every showing, so the same
/// move shown again (an idle re-prompt) starts the animation over.
class DemoRun {
  const DemoRun(this.seq, this.move);

  final int seq;
  final GameDemo move;
}

/// Runs one play session of a card's game: builds rounds, feeds pointer
/// events to the [DragBoard], adapts difficulty and saves the result
/// (FR-DRG-01..04, FR-GAM-02..04). Failures are silent for the child.
@riverpod
class GameHostController extends _$GameHostController {
  static const nextRoundDelay = Duration(milliseconds: 900);

  GameSession? _session;
  GameRound? _round;
  DragBoard? _board;
  Size? _size;
  Timer? _timer;
  bool _saved = false;
  final _clock = Stopwatch();
  int _seq = 0;

  /// Painter repaint trigger; ticks on every accepted pointer event.
  final repaint = ValueNotifier<int>(0);

  /// Last drop, for the return-home / shake animation.
  final lastDrop = ValueNotifier<DropEvent?>(null);

  /// The demo hand now showing, or null (ADR-070). `GameDemoOverlay`
  /// animates it and clears it when it is done.
  final demo = ValueNotifier<DemoRun?>(null);

  /// Where the demo hand is right now, written by `GameDemoOverlay` as it
  /// animates; the drag painter draws the carried piece from it.
  final demoFrame = ValueNotifier<DemoFrame?>(null);

  /// Says the instruction again and replays the demo when the child has
  /// done nothing for a while, backing off (ADR-070).
  late final IdlePrompter _idle = IdlePrompter(onIdle: _onIdle);

  /// 2–3 year olds see the demo every round, others on the first only.
  bool _demoEveryRound = false;
  int _demoSeq = 0;

  /// The provider is gone; the overlay may still tick once before it is.
  bool _disposed = false;
  bool get disposed => _disposed;

  /// The drag round, or null in a tap game.
  RoundSpec? get round => switch (_round) {
    final RoundSpec r => r,
    _ => null,
  };

  /// The memory cards round, or null in a drag game.
  MemoryRound? get memory => switch (_round) {
    final MemoryRound r => r,
    _ => null,
  };

  /// The word to picture round, or null in another game.
  WordPictureRound? get wordPicture => switch (_round) {
    final WordPictureRound r => r,
    _ => null,
  };

  /// The balloon pop round, or null in another game.
  BalloonPopRound? get balloons => switch (_round) {
    final BalloonPopRound r => r,
    _ => null,
  };

  /// The bubble count round, or null in another game.
  BubbleCountRound? get bubbles => switch (_round) {
    final BubbleCountRound r => r,
    _ => null,
  };

  /// The dot-to-dot round, or null in another game.
  DotToDotRound? get dots => switch (_round) {
    final DotToDotRound r => r,
    _ => null,
  };
  DragBoard? get board => _board;
  GameSession? get session => _session;
  String? get gameId => _session?.definition.id;

  @override
  GameViewState build(String cardId) {
    ref.onDispose(() {
      _timer?.cancel();
      _flipBack?.cancel();
      _dotsDone?.cancel();
      repaint.dispose();
      _disposed = true;
      lastDrop.dispose();
      _idle.dispose();
      demo.dispose();
      demoFrame.dispose();
    });
    return const GameViewState();
  }

  /// Builds the session on first layout; rebuilds the round if the board
  /// size changes (rotation) and nothing has been placed yet.
  void layout(Size size) {
    if (size.isEmpty || _size == size && _round != null) return;
    if (_session == null) {
      // The first layout also needs the child's saved level, which is async.
      if (!_starting) {
        _starting = true;
        unawaited(_start(size));
      }
      return;
    }
    _size = size;
    _startRound();
  }

  bool _starting = false;

  Future<void> _start(Size size) async {
    final repo = ref.read(contentRepositoryProvider).value;
    final card = repo?.card(cardId);
    final profile = ref.read(activeProfileProvider).value;
    // The card's games that exist, in its order; each finished Play moves
    // on to the next one, so a letter offers letter to picture, then a
    // drag game, and so on (ADR-032).
    final games = [
      for (final g in card?.gameIds ?? const <String>[])
        if (GameRegistry.of(g) != null && repo?.game(g) != null) g,
    ];
    if (card == null || games.isEmpty) return; // hidden: fail silently
    var done = 0;
    if (profile != null) {
      try {
        done = await ref
            .read(progressServiceProvider)
            .timesDone(profile.id, card.id, StepType.play);
      } on Object catch (e) {
        debugPrint('Loading play count failed (ignored): $e');
      }
    }
    if (!ref.mounted) return;
    final id = games[done % games.length];
    final data = repo!.game(id)!.forGroup(card.group).forCard(card.id);
    final definition = GameRegistry.of(id)!;
    final band =
        profile?.settings.difficultyOverride ??
        profile?.ageBand ??
        AgeBand.preK;
    // Resume where the child left off; a first-time player starts by age.
    int? saved;
    if (profile != null) {
      try {
        saved = await ref
            .read(progressServiceProvider)
            .gameLevel(profile.id, id);
      } on Object catch (e) {
        debugPrint('Loading game level failed (ignored): $e');
      }
    }
    if (!ref.mounted) return;
    _size = size;
    _demoEveryRound = AgeRules(band).gameDemoEveryRound;
    _session = GameSession(
      definition: definition,
      data: data,
      rng: Random(),
      startLevel: saved ?? (band == AgeBand.kinder ? 2 : 1),
    );
    _clock.start();
    _startRound();
    state = GameViewState(
      ready: true,
      round: _session!.roundIndex,
      rounds: _session!.rounds,
    );
  }

  void _startRound() {
    final s = _session!;
    _round = s.startRound(_size!);
    _board = switch (_round) {
      final RoundSpec r => DragBoard(r.spec),
      _ => null,
    };
    lastDrop.value = null;
    repaint.value++;
    _sayInstruction();
    // The hand shows the gesture on the first round, and on every round
    // for 2–3 (ADR-070); then the idle prompt takes over.
    if (s.roundIndex == 0 || _demoEveryRound) {
      _showDemo();
    } else {
      _stopDemo();
    }
    _idle.start();
  }

  /// The round's opening words: the game's instruction leads the round's
  /// first words, or is said on its own when the round says nothing (a
  /// drag game). Said again by the idle prompt.
  void _sayInstruction() {
    _leadIn = true;
    final prompt = round?.prompt;
    if (prompt != null) _say(prompt);
    sayWord();
    if (_leadIn) unawaited(ref.read(voiceProvider).say(_withLeadIn(null)));
  }

  // ---- Demo hand and idle prompt (ADR-070) -------------------------------

  /// Shows the demo hand for the round as it stands now.
  void _showDemo() {
    final s = _session;
    final r = _round;
    final size = _size;
    if (s == null || r == null || size == null || state.done) return;
    final move = s.demoFor(r, size: size, board: _board);
    if (move == null) return _stopDemo();
    demo.value = DemoRun(++_demoSeq, move);
  }

  void _stopDemo() {
    demo.value = null;
    demoFrame.value = null;
  }

  /// The overlay finished showing [run]: the hand goes away.
  void demoDone(DemoRun run) {
    if (!_disposed && identical(demo.value, run)) _stopDemo();
  }

  /// The child has been quiet: say the instruction again and show the
  /// hand, unless a piece is being held or the game is over.
  void _onIdle(int count) {
    if (!ref.mounted || state.done || _round == null) return;
    if (_board?.held != null) return;
    _sayInstruction();
    _showDemo();
  }

  /// Any touch on the screen: the hand stops at once and the quiet spell
  /// starts again.
  void touched() {
    if (_disposed) return;
    if (demo.value != null) _stopDemo();
    _idle.touch();
  }

  /// The screen is in view ([active]) or not (the app is in the background,
  /// or a dialog or another screen is on top): no prompt, no hand, while
  /// it is not.
  void setActive({required bool active}) {
    if (_disposed) return;
    if (active) {
      _idle.resume();
    } else {
      _idle.pause();
      if (demo.value != null) _stopDemo();
    }
  }

  /// The piece the demo hand is carrying and where, or null (drag games).
  ({String pieceId, Offset at})? get demoCarry {
    final at = demoFrame.value?.carry;
    final move = demo.value?.move;
    if (at == null || move is! DragDemo) return null;
    return (pieceId: move.pieceId, at: at);
  }

  /// Whether the next thing said should start with the game's instruction.
  bool _leadIn = false;

  /// [target] led by the game's spoken instruction (`prompt.game.<id>` in
  /// the voice pack), once per round: a child who cannot read hears what to
  /// do, not only a name ("Which picture starts with A?" instead of "A").
  /// The instruction places the target with `{target}`, else the target
  /// follows it. A game whose own words already ask (sound safari, dot to
  /// dot, odd one out) has no instruction, and [target] is said as it is.
  Phrase? _withLeadIn(Phrase? target) {
    if (!_leadIn) return target;
    _leadIn = false;
    final id = _session?.definition.id;
    final book = ref.read(voiceProvider).book;
    final intro = id == null ? null : book.line('prompt.game.$id');
    if (intro == null) return target;
    if (intro.text.contains('{target}')) {
      return Phrase(
        intro.text.replaceAll('{target}', target?.text ?? ''),
        intro.language,
      );
    }
    if (target == null) return intro;
    return Phrase('${intro.text} ${target.text}', intro.language);
  }

  /// A sound effect at the child's level (ADR-049).
  void _sfx(Sfx sfx) => ref.read(sfxProvider).play(sfx);

  /// Speaks [text] in the child's voice language: a prompt or name given in
  /// English is translated when the language has it (`word.<text>`), a
  /// phrase built from card names is said as it is. A failure stays silent
  /// for the child.
  void _say(String text) {
    final voice = ref.read(voiceProvider);
    unawaited(voice.say(_withLeadIn(voice.book.word(text))));
  }

  /// Says card [id]'s name: its recorded clip when the pack ships one, else
  /// spoken (ADR-063). Something that is not a card (a memory face such as
  /// "circle") is said as a word. Led by the game's instruction, the name
  /// is spoken in the same sentence instead.
  void _sayCard(String id) {
    final voice = ref.read(voiceProvider);
    if (voice.book.card(id) == null) return _say(id);
    if (_leadIn) {
      unawaited(voice.say(_withLeadIn(voice.book.card(id))));
      return;
    }
    unawaited(voice.card(id));
  }

  bool pointerDown(int pointer, Offset p) {
    final b = _board;
    if (b == null || state.done) return false;
    final took = b.pointerDown(pointer, p);
    if (took) repaint.value++;
    return took;
  }

  void pointerMove(int pointer, Offset p) {
    final b = _board;
    if (b == null || b.activePointer != pointer) return;
    b.pointerMove(pointer, p);
    repaint.value++;
  }

  void pointerUp(int pointer) {
    final b = _board;
    final s = _session;
    if (b == null || s == null) return;
    final piece = b.held;
    final from = piece == null ? Offset.zero : b.centerOf(piece);
    final result = b.pointerUp(pointer);
    if (result == null || piece == null) return;
    lastDrop.value = DropEvent(
      seq: ++_seq,
      kind: result.kind,
      pieceId: piece.id,
      from: from,
      targetId: result.target?.id,
    );
    switch (result.kind) {
      case DropKind.correct:
        s.correct();
        _sfx(Sfx.snap);
        final payload = piece.payload;
        final words =
            round?.sayOnCorrect?.call(b, piece) ??
            (payload is String ? payload : null);
        if (words != null) _say(words);
        if (b.isComplete) _roundDone();
      case DropKind.wrong:
        s.wrong(piece.id);
        _sfx(Sfx.boing);
      case DropKind.none:
        break;
    }
    repaint.value++;
  }

  /// How long two cards that do not match stay face up.
  static const mismatchDelay = Duration(milliseconds: 1000);
  Timer? _flipBack;

  /// Memory cards: a tap on card [index]. A match says the face and stays
  /// up; a mismatch counts as a miss (the second in a round makes the
  /// first card and its partner glow) and turns back after a moment.
  void tapCard(int index) {
    final m = memory;
    final s = _session;
    if (m == null || s == null || state.done) return;
    final result = m.tap(index);
    switch (result) {
      case MemoryTap.ignored:
        return;
      case MemoryTap.flipped:
        _flipBack?.cancel();
      case MemoryTap.match:
        s.correct();
        _sfx(Sfx.sparkle);
        // A picture face is a card id: say the card's name instead.
        final face = m.cards[index].face;
        _sayCard(face);
        if (m.isComplete) _roundDone();
      case MemoryTap.mismatch:
        final first = m.open.first;
        s.wrong(m.cards[m.partnerOf(first)].id);
        _sfx(Sfx.boing);
        _flipBack?.cancel();
        _flipBack = Timer(mismatchDelay, () {
          if (!ref.mounted) return;
          m.closeMismatch();
          repaint.value++;
        });
    }
    repaint.value++;
  }

  /// Says the word being read again (a tap on it, and at round start).
  void sayWord() {
    if (balloons case final b?) return _sayCard(b.target);
    if (dots != null) return _say(DotToDotGame.prompt);
    if (bubbles case final b?) {
      return _say(
        b.counted ? BubbleCountGame.countPrompt : BubbleCountGame.popPrompt,
      );
    }
    final w = wordPicture;
    if (w == null) return;
    if (w.sound case final letter?) return _saySound(letter);
    final run = w.sequence;
    if (w.prompt == null && run == null) return _sayCard(w.word);
    _say(w.prompt ?? run!.map((c) => c == null ? '...' : _name(c)).join(', '));
  }

  /// Sound safari: the letter's recorded sound when one ships, else the
  /// spoken question with the letter's name (ADR-059).
  void _saySound(String letter) {
    final voice = ref.read(voiceProvider);
    unawaited(
      voice.cardSound(
        letter,
        fallback: voice.book.line(
          SoundSafariGame.question,
          args: {'letter': _name(letter)},
        ),
      ),
    );
  }

  /// Balloon pop: a tap on balloon [index]. One with the called card pops
  /// and says its name (the round ends when all have popped); another
  /// counts as a miss (the second in a round makes a right one glow).
  /// Returns what happened so the board can animate it.
  BalloonTap tapBalloon(int index) {
    final b = balloons;
    final s = _session;
    if (b == null || s == null || state.done) return BalloonTap.ignored;
    final result = b.tap(index);
    switch (result) {
      case BalloonTap.ignored:
        return result;
      case BalloonTap.correct:
        s.correct();
        _sfx(Sfx.pop);
        _sayCard(b.target);
        if (b.isComplete) _roundDone();
      case BalloonTap.wrong:
        final hint = b.nextTarget;
        s.wrong(hint < 0 ? '' : b.balloons[hint].id);
        _sfx(Sfx.boing);
        _sayCard(b.balloons[index].cardId);
    }
    repaint.value++;
    return result;
  }

  /// Bubble count: a tap on bubble [index] pops it and says the count so
  /// far; after the last one the child is asked how many.
  void tapBubble(int index) {
    final b = bubbles;
    if (b == null || state.done) return;
    if (b.tapBubble(index) == BubbleTap.ignored) return;
    _sfx(Sfx.pop);
    _sayCard(b.countCard);
    if (b.counted) _say(BubbleCountGame.countPrompt);
    repaint.value++;
  }

  /// Bubble count: a tap on number [index]. The right one says it and
  /// ends the round; another says its own name, fades and counts as a miss
  /// (the second in a round makes the right one glow).
  void tapCount(int index) {
    final b = bubbles;
    final s = _session;
    if (b == null || s == null || state.done) return;
    switch (b.tapChoice(index)) {
      case WordTap.ignored:
        return;
      case WordTap.correct:
        s.correct();
        _sfx(Sfx.sparkle);
        _sayCard(b.answer);
        _roundDone();
      case WordTap.wrong:
        s.wrong(b.choices[b.answerIndex].id);
        _sfx(Sfx.boing);
        _sayCard(b.choices[index].cardId);
    }
    repaint.value++;
  }

  /// How long a finished dot-to-dot shape shows before the next round.
  static const dotsDoneDelay = Duration(milliseconds: 1200);
  Timer? _dotsDone;

  /// Dot-to-dot: a touch at [p] on the board. The next dot says its number
  /// and joins the line; the last also names the shape and, after a moment
  /// to see it filled, ends the round. Another dot counts as a miss (the
  /// second in a round rings the next dot). Returns what happened.
  DotTap touchDots(Offset p) {
    final d = dots;
    final s = _session;
    if (d == null || s == null || state.done || d.isComplete) {
      return DotTap.ignored;
    }
    final i = d.dotAt(p);
    final result = d.tap(i);
    switch (result) {
      case DotTap.ignored:
        return result;
      case DotTap.correct:
        s.correct();
        _sfx(d.isComplete ? Sfx.sparkle : Sfx.click);
        _say('${i + 1}');
        if (d.isComplete) {
          _say(d.name);
          _dotsDone?.cancel();
          _dotsDone = Timer(dotsDoneDelay, () {
            if (ref.mounted && identical(dots, d)) _roundDone();
          });
        }
      case DotTap.wrong:
        s.wrong('dot_${d.next}');
        _sfx(Sfx.boing);
        _say('${i + 1}');
    }
    repaint.value++;
    return result;
  }

  /// A card's spoken name in the child's voice language, or [id] when the
  /// card is missing.
  String _name(String id) => ref.read(voiceProvider).book.cardName(id);

  /// The picture of card [id] for a drag piece (picture sort); null draws
  /// the plain shape.
  CardPicture? pictureOf(String id) =>
      CardPicture.forCard(ref.read(contentRepositoryProvider).value, id);

  /// Word to picture: a tap on picture [index]. The right one says the word
  /// and ends the round; another says its own name, fades and counts as a
  /// miss (the second in a round makes the right picture glow).
  void tapChoice(int index) {
    final w = wordPicture;
    final s = _session;
    if (w == null || s == null || state.done) return;
    switch (w.tap(index)) {
      case WordTap.ignored:
        return;
      case WordTap.correct:
        s.correct();
        _sfx(Sfx.sparkle);
        if (w.sound case final letter?) {
          // Sound safari links the sound to the word: "B is for bear!"
          unawaited(
            ref
                .read(voiceProvider)
                .line(
                  SoundSafariGame.found,
                  args: {'letter': _name(letter), 'word': _name(w.word)},
                ),
          );
        } else {
          _sayCard(w.word);
        }
        _roundDone();
      case WordTap.wrong:
        s.wrong(w.choices[w.answerIndex].id);
        _sfx(Sfx.boing);
        _sayCard(w.choices[index].cardId);
    }
    repaint.value++;
  }

  void pointerCancel(int pointer) {
    _board?.pointerCancel(pointer);
    repaint.value++;
  }

  void _roundDone() {
    _idle.stop();
    _stopDemo();
    final s = _session!..roundComplete();
    if (s.isFinished) {
      _clock.stop();
      state = state.copyWith(done: true, round: s.roundIndex, stars: s.stars);
      if (!_saved) {
        _saved = true;
        unawaited(_saveLevel(s));
        unawaited(_save(s.stars));
      }
      return;
    }
    state = state.copyWith(round: s.roundIndex);
    _timer?.cancel();
    _timer = Timer(nextRoundDelay, () {
      if (!ref.mounted) return;
      _startRound();
    });
  }

  /// Remembers the level the child reached for next time (FR-GAM-02).
  Future<void> _saveLevel(GameSession s) async {
    final profile = ref.read(activeProfileProvider).value;
    if (profile == null) return;
    try {
      await ref
          .read(progressServiceProvider)
          .saveGameLevel(profile.id, s.definition.id, s.level);
    } on Object catch (e) {
      debugPrint('Saving game level failed (ignored): $e');
    }
  }

  Future<void> _save(int stars) => saveCompletion(
    ref,
    cardId: cardId,
    step: StepType.play,
    activity: _round is RoundSpec
        ? ActivityType.dragGame
        : ActivityType.miniGame,
    stars: stars,
    gameId: gameId,
    durationSec: _clock.elapsed.inSeconds,
  );
}
