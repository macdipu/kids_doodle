import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/games/bubble_count.dart';
import 'package:smart_kids_doodle/core/games/dot_to_dot.dart';
import 'package:smart_kids_doodle/core/games/feed_monster.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/balloon_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/bubble_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/dot_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/drag_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/memory_board_view.dart';

import '../../core/audio/clip_player_test.dart' show FakeClips;
import '../../core/audio/sfx_test.dart' show FakeSfx;
import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, settle;

void main() {
  // The seven drag games, each played from a shape, colour or number card
  // that lists it (letters no longer carry them, ADR-062). `playedBefore`
  // turns Play to the game.
  for (final (card, game) in const [
    ('shapes_circle', 'shape_sorter'),
    ('shapes_square', 'shadow_match'),
    ('colors_red', 'color_sort'),
    ('shapes_pentagon', 'size_order'),
    ('latin_13', 'number_train'),
    ('latin_1', 'count_drop'),
    ('shapes_heart', 'build_picture'),
  ]) {
    testWidgets(
      'play step ($game): wrong drop is harmless, 3 rounds reach the reward',
      (tester) async {
        late ContentRepository repo;
        await tester.runAsync(() async {
          repo = await ContentRepository.load(DiskPackAssets());
        });
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final audio = FakeAudio();
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            contentRepositoryProvider.overrideWith((ref) => repo),
            audioServiceProvider.overrideWithValue(audio),
          ],
        );
        addTearDown(container.dispose);
        await container.read(contentRepositoryProvider.future);
        final child = (await tester.runAsync(
          () => container
              .read(profileRepositoryProvider)
              .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
        ))!;
        await tester.runAsync(() async {
          await container.read(activeProfileProvider.notifier).select(child);
          await playedBefore(db, child.id, card, repo, game);
        });

        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          UncontrolledProviderScope(container: container, child: const App()),
        );
        container.read(routerProvider).go('/card/$card/play');
        await settle(tester);
        expect(find.byKey(dragBoardKey), findsOneWidget);

        final provider = gameHostControllerProvider(card);
        final controller = container.read(provider.notifier);
        final origin = tester.getTopLeft(find.byKey(dragBoardKey));
        expect(controller.round, isNotNull);
        // The round opens with the game's spoken instruction, so a child
        // who cannot read knows to drag (UX audit 2026-12, FR-GAM-01).
        expect(
          audio.spoken.first,
          contains(game == 'count_drop' ? 'basket' : 'Drag'),
        );

        Future<void> drag(Offset from, Offset to) async {
          final g = await tester.startGesture(origin + from);
          await g.moveTo(origin + to + const Offset(0, DragBoard.liftOffset));
          await g.up();
          await tester.pump();
        }

        // One deliberate wrong drop first: nothing is placed, no error shown.
        // Count and drop has no wrong place to drop on.
        final first = controller.round!.spec;
        final piece = first.pieces.last;
        final wrongs = first.targets.where((t) => !first.matches(piece, t));
        if (wrongs.isNotEmpty) {
          await drag(piece.home, wrongs.first.center);
          expect(controller.board!.isPlaced(piece), isFalse);
          expect(controller.session!.totalMisses, 1);
        }

        for (var r = 0; r < 3; r++) {
          final spec = controller.round!.spec;
          final board = controller.board!;
          for (final p in spec.pieces) {
            // Spares stay out; a slot that is full takes no more.
            if (board.isComplete) break;
            if (board.isPlaced(p)) continue;
            final t = spec.targets.firstWhere(
              (t) =>
                  spec.matches(p, t) &&
                  board.placedIdsOn(t.id).length < t.capacity,
            );
            await drag(p.home, t.center);
          }
          await settle(tester, rounds: 2);
          await tester.pump(GameHostController.nextRoundDelay);
        }
        await settle(tester);

        // Result saved and the reward screen is up.
        final stars = await tester.runAsync(
          () =>
              container.read(progressServiceProvider).stepStars(child.id, card),
        );
        expect(stars![StepType.play], 3);
        // The level reached is remembered for the next session (FR-GAM-02).
        final level = await tester.runAsync(
          () =>
              container.read(progressServiceProvider).gameLevel(child.id, game),
        );
        // Count and drop can ask for 1 item a round, so 3 rounds may give only
        // the 3 correct drops that reach level 2. The shape games go on to
        // their colour level (ADR-061).
        expect(level, switch (game) {
          'count_drop' => greaterThanOrEqualTo(2),
          'shape_sorter' || 'shadow_match' => 4,
          _ => 3,
        });
        expect(find.byKey(const Key('reward_star_on')), findsNWidgets(3));
        // First finished step of the card also wins its sticker.
        expect(find.byKey(const Key('reward_sticker')), findsOneWidget);
        expect(audio.spoken, isNotEmpty);
      },
    );
  }

  testWidgets(
    'play step (memory_cards): a miss turns back, 3 rounds reach the reward',
    (tester) async {
      const card = 'latin_X';
      late ContentRepository repo;
      await tester.runAsync(() async {
        repo = await ContentRepository.load(DiskPackAssets());
      });
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final audio = FakeAudio();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          contentRepositoryProvider.overrideWith((ref) => repo),
          audioServiceProvider.overrideWithValue(audio),
        ],
      );
      addTearDown(container.dispose);
      await container.read(contentRepositoryProvider.future);
      final child = (await tester.runAsync(
        () => container
            .read(profileRepositoryProvider)
            .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
      ))!;
      await tester.runAsync(() async {
        await container.read(activeProfileProvider.notifier).select(child);
        await playedBefore(db, child.id, card, repo, 'memory_cards');
      });
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const App()),
      );
      container.read(routerProvider).go('/card/$card/play');
      await settle(tester);
      expect(find.byKey(memoryBoardKey), findsOneWidget);
      expect(find.byKey(dragBoardKey), findsNothing);
      final controller = container.read(
        gameHostControllerProvider(card).notifier,
      );

      Future<void> tapCard(int i) async {
        await tester.tap(find.byKey(Key('memory_card_$i')));
        await tester.pump();
      }

      // One miss: two cards that differ stay up a moment, then turn back.
      var m = controller.memory!;
      final other = m.cards.indexWhere((c) => c.face != m.cards[0].face);
      await tapCard(0);
      await tapCard(other);
      expect(m.open, [0, other]);
      expect(controller.session!.totalMisses, 1);
      await tester.pump(GameHostController.mismatchDelay);
      expect(m.open, isEmpty);

      for (var r = 0; r < 3; r++) {
        m = controller.memory!;
        for (var i = 0; i < m.cards.length; i++) {
          if (m.isFaceUp(i)) continue;
          await tapCard(i);
          await tapCard(m.partnerOf(i));
        }
        expect(m.isComplete, isTrue);
        await settle(tester, rounds: 2);
        await tester.pump(GameHostController.nextRoundDelay);
      }
      await settle(tester);

      final stars = await tester.runAsync(
        () => container.read(progressServiceProvider).stepStars(child.id, card),
      );
      expect(stars![StepType.play], 3);
      expect(find.byKey(const Key('reward_star_on')), findsNWidgets(3));
      // Each match says its face.
      expect(audio.spoken, contains(m.cards[0].face));
    },
  );

  testWidgets('play step (color_memory): faces are colour pictures, never '
      'words, and a match says the colour', (tester) async {
    const card = 'colors_red'; // color sort, picture sort, colour memory
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await playedBefore(db, child.id, card, repo, 'color_memory');
    });
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    final controller = container.read(
      gameHostControllerProvider(card).notifier,
    );
    expect(controller.gameId, 'color_memory');
    final m = controller.memory!;
    const i = 0;
    await tester.tap(find.byKey(const Key('memory_card_$i')));
    await tester.pump();
    await tester.tap(find.byKey(Key('memory_card_${m.partnerOf(i)}')));
    await tester.pump();
    expect(m.matched, hasLength(2));
    final board = find.byKey(memoryBoardKey);
    expect(
      find.descendant(of: board, matching: find.byType(CardFace)),
      findsNWidgets(2),
    );
    expect(
      find.descendant(of: board, matching: find.byType(Text)),
      findsNothing,
    );
    expect(audio.spoken, contains(repo.card(m.cards[i].face)!.display));
  });

  testWidgets('play takes turns: after one finished Play the card opens '
      'its next game', (tester) async {
    const card = 'latin_I'; // letter to picture, then missing letter
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(FakeAudio()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await db
          .into(db.cardProgress)
          .insert(
            CardProgressCompanion.insert(
              profileId: child.id,
              cardId: card,
              step: StepType.play.name,
              attempts: const Value(1),
              updatedAt: 0,
            ),
          );
    });
    final games = repo.card(card)!.gameIds;
    expect(games.take(2), ['letter_picture', 'missing_letter']);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    final controller = container.read(
      gameHostControllerProvider(card).notifier,
    );
    expect(controller.gameId, 'missing_letter');
  });

  testWidgets('missing letter on B: A, gap, C is spoken; a tap on B fills '
      'the gap and ends the round', (tester) async {
    const card = 'latin_B';
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await playedBefore(db, child.id, card, repo, 'missing_letter');
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    final controller = container.read(
      gameHostControllerProvider(card).notifier,
    );
    expect(controller.gameId, 'missing_letter');
    final round = controller.wordPicture!;
    expect(round.answer, card);
    // Level 1 shows three letters with B as the gap: A _ C or _ C D.
    final run = round.sequence!;
    expect(
      run,
      anyOf([
        equals(['latin_A', null, 'latin_C']),
        equals([null, 'latin_C', 'latin_D']),
      ]),
    );
    // The game's instruction leads the run (UX audit 2026-12).
    expect(
      audio.spoken.last,
      anyOf(
        'Which letter is missing? A, ..., C',
        'Which letter is missing? ..., C, D',
      ),
    );
    expect(find.byKey(const Key('sequence_1')), findsOneWidget);

    await tester.tap(find.byKey(Key('word_choice_${round.answerIndex}')));
    await tester.pump();
    expect(round.isComplete, isTrue);
    expect(audio.spoken.last, 'B');
  });

  testWidgets('letter to picture on B at the lowercase level: b is shown '
      'and spoken; a tap on a B picture ends the round', (tester) async {
    const card = 'latin_B';
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await playedBefore(db, child.id, card, repo, 'letter_picture');
      await container
          .read(progressServiceProvider)
          .saveGameLevel(child.id, 'letter_picture', 4);
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    final controller = container.read(
      gameHostControllerProvider(card).notifier,
    );
    expect(controller.gameId, 'letter_picture');
    final round = controller.wordPicture!;
    expect(round.word, 'latin_lower_b');
    expect(round.choices, hasLength(4));
    expect(audio.spoken.last, 'Which picture starts with b?');
    final shown = tester.widget<CardFace>(
      find.descendant(
        of: find.byKey(const Key('word_picture_word')),
        matching: find.byType(CardFace),
      ),
    );
    expect(shown.card.id, 'latin_lower_b');

    await tester.tap(find.byKey(Key('word_choice_${round.answerIndex}')));
    await tester.pump();
    expect(round.isComplete, isTrue);
    await tester.pump(const Duration(seconds: 1));
  });

  for (final recorded in [false, true]) {
    testWidgets('sound safari on B (${recorded ? 'recorded' : 'spoken'} '
        'sound): a speaker, never the letter; a wrong animal says its name '
        'and fades, the bear ends the round', (tester) async {
      const card = 'latin_B';
      late ContentRepository repo;
      await tester.runAsync(() async {
        repo = await ContentRepository.load(DiskPackAssets());
      });
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final audio = FakeAudio();
      final clips = FakeClips({if (recorded) 'audio/letters/b_sound.m4a'});
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          contentRepositoryProvider.overrideWith((ref) => repo),
          audioServiceProvider.overrideWithValue(audio),
          clipPlayerProvider.overrideWithValue(clips),
        ],
      );
      addTearDown(container.dispose);
      await container.read(contentRepositoryProvider.future);
      final child = (await tester.runAsync(
        () => container
            .read(profileRepositoryProvider)
            .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
      ))!;
      await tester.runAsync(() async {
        await container.read(activeProfileProvider.notifier).select(child);
        await playedBefore(db, child.id, card, repo, 'sound_safari');
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const App()),
      );
      container.read(routerProvider).go('/card/$card/play');
      await settle(tester);
      final controller = container.read(
        gameHostControllerProvider(card).notifier,
      );
      expect(controller.gameId, 'sound_safari');
      final round = controller.wordPicture!;
      expect(round.sound, card);
      expect(round.answer, 'animals_bear');
      expect(round.choices, hasLength(2));
      // The letter is heard, never shown: a speaker instead of a card.
      expect(
        find.descendant(
          of: find.byKey(const Key('word_picture_word')),
          matching: find.byType(CardFace),
        ),
        findsNothing,
      );
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
      if (recorded) {
        expect(clips.played, ['audio/letters/b_sound.m4a']);
        expect(audio.spoken, isNot(contains('B! Which one starts with B?')));
      } else {
        expect(clips.played, isEmpty);
        expect(audio.spoken.last, 'B! Which one starts with B?');
      }

      // A tap on the speaker asks again.
      clips.played.clear();
      audio.spoken.clear();
      await tester.tap(find.byKey(const Key('word_picture_word')));
      await tester.pump();
      expect(recorded ? clips.played : audio.spoken, hasLength(1));

      final wrong = 1 - round.answerIndex;
      final wrongName = repo.card(round.choices[wrong].cardId)!.display;
      await tester.tap(find.byKey(Key('word_choice_$wrong')));
      await tester.pump();
      expect(round.tried, {wrong});
      expect(audio.spoken.last, wrongName);

      await tester.tap(find.byKey(Key('word_choice_${round.answerIndex}')));
      await tester.pump();
      expect(round.isComplete, isTrue);
      expect(audio.spoken.last, 'B is for Bear!');
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('balloon pop on B: B is called; a touch on a B balloon pops '
      'it and says B; popping every B ends the round', (tester) async {
    const card = 'latin_B';
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await playedBefore(db, child.id, card, repo, 'balloon_pop');
    });
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    final controller = container.read(
      gameHostControllerProvider(card).notifier,
    );
    expect(controller.gameId, 'balloon_pop');
    expect(find.byKey(balloonBoardKey), findsOneWidget);
    final round = controller.balloons!;
    expect(round.target, card);
    expect(audio.spoken, isNotEmpty);
    expect(audio.spoken.first, matches(RegExp(r'\bB\b')));

    // Let the balloons rise into view, then touch each B balloon where the
    // board draws it.
    await tester.pump(const Duration(seconds: 4));
    final origin = tester.getTopLeft(find.byKey(balloonBoardKey));
    for (var guard = 0; guard < 40 && !round.isComplete; guard++) {
      await tester.pump(const Duration(milliseconds: 250));
      final t = tester
          .state<BalloonBoardViewState>(find.byType(BalloonBoardView))
          .time;
      for (var i = 0; i < round.balloons.length; i++) {
        if (round.balloons[i].cardId != card || round.popped.contains(i)) {
          continue;
        }
        final c = round.centerAt(i, t);
        if (round.hit(c, t) != i) continue;
        await tester.tapAt(origin + c);
        await tester.pump();
        break;
      }
    }
    expect(round.isComplete, isTrue);
    expect(audio.spoken.last, 'B');
  });

  testWidgets('bubble count on 3: three bubbles count out loud, then a tap '
      'on 3 ends the round', (tester) async {
    const card = 'latin_3';
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await playedBefore(db, child.id, card, repo, 'bubble_count');
    });
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    final controller = container.read(
      gameHostControllerProvider(card).notifier,
    );
    expect(controller.gameId, 'bubble_count');
    expect(find.byKey(bubbleBoardKey), findsOneWidget);
    final round = controller.bubbles!;
    expect(round.bubbles, hasLength(3));
    expect(audio.spoken.last, BubbleCountGame.popPrompt);

    // A number does nothing while bubbles are left.
    await tester.tap(find.byKey(Key('count_choice_${round.answerIndex}')));
    await tester.pump();
    expect(round.isComplete, isFalse);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(Key('bubble_$i')));
      await tester.pump();
    }
    expect(audio.spoken.sublist(audio.spoken.length - 4), [
      '1',
      '2',
      '3',
      BubbleCountGame.countPrompt,
    ]);
    await tester.tap(find.byKey(Key('count_choice_${round.answerIndex}')));
    await tester.pump();
    expect(round.isComplete, isTrue);
    expect(audio.spoken.last, '3');
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('dot-to-dot on 4: touching the dots in order says 1, 2, 3...; '
      'the last names the shape and the round ends', (tester) async {
    const card = 'latin_4';
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await playedBefore(db, child.id, card, repo, 'dot_to_dot');
    });
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    final controller = container.read(
      gameHostControllerProvider(card).notifier,
    );
    expect(controller.gameId, 'dot_to_dot');
    final round = controller.dots!;
    expect(audio.spoken.last, DotToDotGame.prompt);
    final origin = tester.getTopLeft(find.byKey(dotBoardKey));

    // The last dot first is a miss.
    await tester.tapAt(origin + round.dots.last);
    await tester.pump();
    expect(round.joined, 0);
    expect(controller.session!.totalMisses, 1);

    for (var i = 0; i < round.dots.length; i++) {
      await tester.tapAt(origin + round.dots[i]);
      await tester.pump();
      expect(round.joined, i + 1);
    }
    expect(round.isComplete, isTrue);
    expect(audio.spoken.last, round.name);
    expect(audio.spoken[audio.spoken.length - 2], '${round.dots.length}');
    expect(container.read(gameHostControllerProvider(card)).round, 0);
    await tester.pump(GameHostController.dotsDoneDelay);
    expect(container.read(gameHostControllerProvider(card)).round, 1);
  });

  testWidgets('feed the monster on B: B is called; a wrong cookie bounces '
      'back; each B cookie dragged into the mouth is eaten', (tester) async {
    const card = 'latin_B';
    late ContentRepository repo;
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final audio = FakeAudio();
    final sfx = FakeSfx();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        contentRepositoryProvider.overrideWith((ref) => repo),
        audioServiceProvider.overrideWithValue(audio),
        sfxPlayerProvider.overrideWithValue(sfx),
      ],
    );
    addTearDown(container.dispose);
    await container.read(contentRepositoryProvider.future);
    final child = (await tester.runAsync(
      () => container
          .read(profileRepositoryProvider)
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.preK),
    ))!;
    await tester.runAsync(() async {
      await container.read(activeProfileProvider.notifier).select(child);
      await playedBefore(db, child.id, card, repo, 'feed_monster');
    });
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go('/card/$card/play');
    await settle(tester);
    final controller = container.read(
      gameHostControllerProvider(card).notifier,
    );
    expect(controller.gameId, 'feed_monster');
    expect(audio.spoken, isNotEmpty);
    expect(audio.spoken.first, matches(RegExp(r'\bB\b')));
    final spec = controller.round!.spec;
    final mouth = spec.targets.single;
    final origin = tester.getTopLeft(find.byKey(dragBoardKey));

    Future<void> feed(Piece p) async {
      final g = await tester.startGesture(origin + p.home);
      await g.moveTo(
        origin + mouth.center + const Offset(0, DragBoard.liftOffset),
      );
      await g.up();
      await tester.pump();
    }

    final wrong = spec.pieces.firstWhere((p) => !spec.matches(p, mouth));
    await feed(wrong);
    expect(controller.board!.placedOn(wrong), isNull);
    expect(controller.session!.totalMisses, 1);
    expect(sfx.played.single.$1, Sfx.boing);

    for (final p in spec.pieces.where((p) => spec.matches(p, mouth))) {
      await feed(p);
      expect(controller.board!.placedOn(p)?.id, mouth.id);
      expect(audio.spoken.last, FeedMonsterGame.yum);
      expect(sfx.played.last.$1, Sfx.snap);
    }
    expect(controller.board!.isComplete, isTrue);
    await tester.pump(const Duration(seconds: 1));
  });
}

/// Records that [card]'s Play step was finished as often as it takes for
/// the next Play to open [game] (Play takes turns through the card's games).
Future<void> playedBefore(
  AppDatabase db,
  String profileId,
  String card,
  ContentRepository repo,
  String game,
) async {
  final games = [
    for (final g in repo.card(card)!.gameIds)
      if (GameRegistry.of(g) != null && repo.game(g) != null) g,
  ];
  final times = games.indexOf(game);
  expect(times, greaterThanOrEqualTo(0), reason: '$card has no $game');
  if (times == 0) return;
  await db
      .into(db.cardProgress)
      .insert(
        CardProgressCompanion.insert(
          profileId: profileId,
          cardId: card,
          step: StepType.play.name,
          attempts: Value(times),
          updatedAt: 0,
        ),
      );
}
