import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/sticker_badge.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;

void main() {
  late ContentRepository repo;
  setUpAll(() async => repo = await ContentRepository.load(DiskPackAssets()));

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [contentRepositoryProvider.overrideWith((ref) => repo)],
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: child),
        ),
      ),
    );
    await tester.pump();
  }

  // Hard rule 2: a shape card shows the shape (its coloring page), never
  // its name.
  for (final plain in [false, true]) {
    testWidgets('a shape card face is its picture, not its name '
        '(plain: $plain)', (tester) async {
      await pump(
        tester,
        CardFace(
          repo.card('shapes_star')!,
          plain: plain,
          glyphKey: const Key('face'),
        ),
      );
      expect(find.byType(Text), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('face')),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.image_rounded), findsNothing); // art loaded
    });
  }

  testWidgets('a shape sticker shows the shape, not its name', (tester) async {
    await pump(tester, StickerBadge(card: repo.card('shapes_heart')!));
    expect(find.byType(Text), findsNothing);
    expect(find.byType(CardFace), findsOneWidget);
  });

  // Hard rule 2 again: a colour card shows a thing of that colour (its
  // coloring page), never the colour's name.
  for (final id in ['colors_red', 'colors_white']) {
    for (final plain in [false, true]) {
      testWidgets('a colour card face is its picture, not its name '
          '($id, plain: $plain)', (tester) async {
        await pump(
          tester,
          CardFace(repo.card(id)!, plain: plain, glyphKey: const Key('face')),
        );
        expect(find.byType(Text), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(const Key('face')),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.image_rounded), findsNothing);
      });
    }
  }

  testWidgets('a colour sticker shows the picture, not its name', (
    tester,
  ) async {
    await pump(tester, StickerBadge(card: repo.card('colors_blue')!));
    expect(find.byType(Text), findsNothing);
    expect(find.byType(CardFace), findsOneWidget);
  });
}
