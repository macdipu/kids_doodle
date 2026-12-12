import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/app/app.dart';
import 'package:smart_kids_doodle/app/router.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/games/odd_one_out.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_items_screen.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/drag_board_view.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';
import 'package:smart_kids_doodle/features/meet/meet_screen.dart';

import '../../core/content/content_repository_test.dart' show DiskPackAssets;
import '../child_flow/child_flow_test.dart' show FakeAudio, isEnabled, settle;

void main() {
  late ContentRepository repo;
  late AppDatabase db;
  late FakeAudio audio;
  late ProviderContainer container;

  Future<void> start(WidgetTester tester, String path) async {
    await tester.runAsync(() async {
      repo = await ContentRepository.load(DiskPackAssets());
    });
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    audio = FakeAudio();
    container = ProviderContainer(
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
          .create(nickname: 'Kid', avatar: 'fox', ageBand: AgeBand.kinder),
    ))!;
    await tester.runAsync(
      () => container.read(activeProfileProvider.notifier).select(child),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    container.read(routerProvider).go(path);
    await settle(tester);
  }

  test('picture cards have no tracing steps', () async {
    final repo = await ContentRepository.load(DiskPackAssets());
    final cat = repo.card('animals_cat')!;
    expect(cat.isPicture, isTrue);
    expect(cat.group, 'animals');
    expect(availableSteps(cat), {StepType.meet, StepType.color, StepType.play});
    expect(repo.card('latin_A')!.group, 'letters');
  });

  test('colour cards have no tracing steps', () async {
    final repo = await ContentRepository.load(DiskPackAssets());
    final red = repo.card('colors_red')!;
    expect(red.group, 'colors');
    expect(availableSteps(red), {StepType.meet, StepType.color, StepType.play});
    for (final step in strokeSteps) {
      expect(stepRoute(red, step), isNull, reason: '$step');
    }
    expect(stepRoute(red, StepType.play), '/card/colors_red/play');
  });

  testWidgets('color picker: category row switches letters to animals', (
    tester,
  ) async {
    await start(tester, '/activities/color');

    for (final g in [
      'letters',
      'animals',
      'birds',
      'fruits',
      'vegetables',
      'vehicles',
      'things',
    ]) {
      expect(find.byKey(Key('group_$g')), findsOneWidget, reason: g);
    }
    // Letters first.
    expect(find.byKey(const Key('pick_latin_A')), findsOneWidget);
    expect(find.byKey(const Key('pick_animals_cat')), findsNothing);

    // Colours show a palette, not the red card's apple, so they do not
    // look like the fruits (UX audit minor 11).
    expect(find.byKey(const Key('group_icon_colors')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('group_colors')),
        matching: find.byType(CardFace),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('group_fruits')),
        matching: find.byType(CardFace),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('group_animals')));
    await settle(tester);
    expect(audio.spoken, contains('Animals'));
    expect(find.byKey(const Key('pick_latin_A')), findsNothing);
    expect(find.byKey(const Key('pick_animals_cat')), findsOneWidget);
    expect(find.byKey(const Key('pick_birds_owl')), findsNothing);
  });

  testWidgets('trace picker offers letters and words, not pictures', (
    tester,
  ) async {
    await start(tester, '/activities/dotTrace');
    expect(find.byKey(const Key('group_letters')), findsOneWidget);
    expect(find.byKey(const Key('group_words')), findsOneWidget);
    expect(find.byKey(const Key('group_animals')), findsNothing);
    expect(find.byKey(const Key('pick_latin_A')), findsOneWidget);
    await tester.tap(find.byKey(const Key('group_words')));
    await settle(tester);
    expect(find.byKey(const Key('pick_words_cat')), findsOneWidget);
    expect(find.byKey(const Key('pick_latin_A')), findsNothing);
  });

  testWidgets('meet journey stays in its group and returns to it at the end', (
    tester,
  ) async {
    await start(tester, '/activities/meet?group=birds');
    await tester.tap(find.byKey(const Key('pick_birds_toucan')));
    await settle(tester);
    expect(
      tester.widget<MeetScreen>(find.byType(MeetScreen)).cardId,
      'birds_toucan',
    );
    expect(audio.spoken, contains('Toucan'));

    await tester.tap(find.byKey(const Key('next_button')));
    await settle(tester);
    expect(
      tester.widget<MeetScreen>(find.byType(MeetScreen)).cardId,
      'birds_peacock',
    );

    // The peacock is the last bird: back to the meet picker on birds, not on to
    // the fruits.
    await tester.tap(find.byKey(const Key('next_button')));
    await settle(tester);
    final picker = tester.widget<ActivityItemsScreen>(
      find.byType(ActivityItemsScreen),
    );
    expect(picker.step, StepType.meet);
    expect(picker.group, 'birds');
    expect(find.byKey(const Key('pick_birds_owl')), findsOneWidget);
  });

  testWidgets('play on a picture card deals picture memory cards', (
    tester,
  ) async {
    await start(tester, '/card/animals_frog/play');
    await tester.tap(find.byKey(const Key('memory_card_0')));
    await settle(tester, rounds: 2);
    final faces = tester
        .widgetList<CardFace>(
          find.descendant(
            of: find.byKey(const Key('memory_board')),
            matching: find.byType(CardFace),
          ),
        )
        .toList();
    expect(faces, hasLength(1));
    expect(faces.single.card.group, 'animals');
  });

  testWidgets('the next picture card plays picture sort: a picture dropped '
      'in its colour stays there', (tester) async {
    // Picture cards start on different games: the frog plays memory
    // first, the cat sorts and the dog finds the odd one out.
    await start(tester, '/card/animals_cat/play');
    expect(find.byKey(dragBoardKey), findsOneWidget);
    final host = container.read(
      gameHostControllerProvider('animals_cat').notifier,
    );
    final spec = host.round!.spec;
    final piece = spec.pieces.first;
    expect(host.round!.looks[piece.id]!.picture, piece.id);
    expect(host.pictureOf(piece.id), isNotNull);
    final bucket = spec.targets.firstWhere((t) => spec.matches(piece, t));
    final origin = tester.getTopLeft(find.byKey(dragBoardKey));
    final g = await tester.startGesture(origin + piece.home);
    await g.moveTo(
      origin + bucket.center + const Offset(0, DragBoard.liftOffset),
    );
    await g.up();
    await tester.pump();
    expect(host.board!.placedOn(piece)?.id, bucket.id);
  });

  testWidgets('picture hub: no tracing steps, color opens after meet', (
    tester,
  ) async {
    await start(tester, '/card/fruits_apple');
    expect(find.byKey(const Key('hub_glyph')), findsOneWidget);
    expect(find.byKey(const Key('step_watch')), findsNothing);
    expect(find.byKey(const Key('step_dotTrace')), findsNothing);
    expect(find.byKey(const Key('step_freeTrace')), findsNothing);
    expect(isEnabled(tester, 'step_meet'), isTrue);
    // Meet and color are the card's first two steps, so both are open.
    expect(isEnabled(tester, 'step_color'), isTrue);
    expect(isEnabled(tester, 'step_play'), isFalse);
  });

  testWidgets('play a word: the word is spoken, a wrong picture says its '
      'name, the right one ends the round', (tester) async {
    await start(tester, '/card/words_cat/play');
    final host = container.read(
      gameHostControllerProvider('words_cat').notifier,
    );
    final round = host.wordPicture!;
    expect(find.byKey(const Key('word_picture_word')), findsOneWidget);
    final word = repo.card(round.word)!.display;
    // The round opens with the game's instruction (UX audit 2026-12).
    expect(audio.spoken.last, 'Find the $word!');

    final wrong = round.answerIndex == 0 ? 1 : 0;
    await tester.tap(find.byKey(Key('word_choice_$wrong')));
    await tester.pump();
    expect(audio.spoken.last, repo.card(round.choices[wrong].cardId)!.display);
    expect(round.isComplete, isFalse);

    await tester.tap(find.byKey(Key('word_choice_${round.answerIndex}')));
    await tester.pump();
    expect(round.isComplete, isTrue);
    expect(audio.spoken.last, word);
    expect(container.read(gameHostControllerProvider('words_cat')).round, 1);
    // A word card asks for its own word.
    expect(round.word, 'words_cat');
  });

  testWidgets('odd one out on the dog: the question is spoken, the dog is '
      'among the pictures that belong, the odd one ends the round', (
    tester,
  ) async {
    await start(tester, '/card/animals_dog/play');
    final host = container.read(
      gameHostControllerProvider('animals_dog').notifier,
    );
    expect(host.gameId, 'odd_one_out');
    final round = host.wordPicture!;
    expect(audio.spoken.last, OddOneOutGame.question);
    expect(round.choices.map((c) => c.cardId), contains('animals_dog'));
    expect(repo.card(round.answer)!.group, isNot('animals'));
    // The top shows a speaker, not a word; a tap asks again.
    await tester.tap(find.byKey(const Key('word_picture_word')));
    await tester.pump();
    expect(audio.spoken.last, OddOneOutGame.question);
    await tester.tap(find.byKey(Key('word_choice_${round.answerIndex}')));
    await tester.pump();
    expect(round.isComplete, isTrue);
    expect(audio.spoken.last, repo.card(round.answer)!.display);
  });

  testWidgets('play on B: the letter is spoken, its picture starts with B', (
    tester,
  ) async {
    await start(tester, '/card/latin_B/play');
    final host = container.read(gameHostControllerProvider('latin_B').notifier);
    final round = host.wordPicture!;
    expect(round.word, 'latin_B');
    expect(find.byKey(const Key('word_picture_word')), findsOneWidget);
    expect(audio.spoken.last, 'Which picture starts with B?');
    expect(repo.card(round.answer)!.display, startsWith('B'));
    await tester.tap(find.byKey(Key('word_choice_${round.answerIndex}')));
    await tester.pump();
    expect(round.isComplete, isTrue);
  });

  testWidgets('watch a word: letters written in turn, each one spoken', (
    tester,
  ) async {
    await start(tester, '/card/words_cat');
    expect(find.byKey(const Key('step_watch')), findsOneWidget);

    await start(tester, '/card/words_cat/watch');
    expect(find.byKey(const Key('word_letter_2')), findsOneWidget);
    expect(audio.spoken.where((s) => s.length == 1), ['C']);

    // The word takes a few seconds; step through it like real frames.
    for (var i = 0; i < 300; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(audio.spoken.where((s) => s.length == 1), ['C', 'A', 'T']);

    // Replay starts the word over from its first letter.
    await tester.tap(find.byKey(const Key('replay_button')));
    await tester.pump();
    expect(audio.spoken.last, 'C');
  });
}
