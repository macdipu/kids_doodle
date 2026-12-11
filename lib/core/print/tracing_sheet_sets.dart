import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/print/tracing_sheet_layout.dart';

/// The groups a parent can print, each one card type from the content.
enum TracingSheetSet {
  uppercase(CardType.letterUpper, 'Capital letters'),
  lowercase(CardType.letterLower, 'Small letters'),
  numbers(CardType.number, 'Numbers'),
  shapes(CardType.shape, 'Shapes');

  TracingSheetSet(this.type, this.label);

  final CardType type;

  /// Parent Zone label and PDF title.
  final String label;

  /// Handwriting midline only makes sense for writing.
  bool get midline => this != shapes;
}

/// The cards of [set] that have one stroke set of their own, in teaching
/// order. Cards traced as several glyphs (10–20, words) are left out.
List<SheetGlyph> tracingSheetGlyphs(
  ContentRepository content,
  TracingSheetSet set,
) {
  final cards = <ContentCard>[
    for (final w in WorldId.values) ...content.cardsFor(w, type: set.type),
  ]..sort((a, b) => a.order.compareTo(b.order));
  return [
    for (final c in cards)
      if (c.letters.isEmpty)
        if (content.strokes(c.id) case final s?)
          if (s.strokes.isNotEmpty) SheetGlyph(c.id, s),
  ];
}
