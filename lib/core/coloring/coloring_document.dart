import 'dart:ui';

/// How a region is filled. Solid only for now; rainbow, glitter and pattern
/// fills (FR-COL-06/07) extend this sealed type.
sealed class Fill {
  const Fill();

  Map<String, dynamic> toJson();

  /// Returns null for an unknown type, so a document saved by a newer app
  /// still loads (that region is simply left unfilled).
  static Fill? fromJson(Map<String, dynamic> json) => switch (json['type']) {
    'solid' when json['color'] is int => SolidFill(Color(json['color'] as int)),
    _ => null,
  };
}

class SolidFill extends Fill {
  const SolidFill(this.color);

  final Color color;

  @override
  Map<String, dynamic> toJson() => {'type': 'solid', 'color': color.toARGB32()};

  @override
  bool operator ==(Object other) => other is SolidFill && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

/// Immutable snapshot of a page's fills.
class ColoringDocument {
  const ColoringDocument([this.fills = const {}]);

  /// Loads a saved document, dropping fills it does not understand.
  factory ColoringDocument.fromJson(Map<String, dynamic> json) {
    final raw = json['fills'];
    final fills = <String, Fill>{};
    if (raw is Map<String, dynamic>) {
      for (final e in raw.entries) {
        final value = e.value;
        final fill = value is Map<String, dynamic>
            ? Fill.fromJson(value)
            : null;
        if (fill != null) fills[e.key] = fill;
      }
    }
    return ColoringDocument(fills);
  }

  final Map<String, Fill> fills;

  ColoringDocument withFill(String regionId, Fill fill) =>
      ColoringDocument({...fills, regionId: fill});

  int get filledCount => fills.length;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'fills': {for (final e in fills.entries) e.key: e.value.toJson()},
  };
}

/// Applies actions to a document and keeps the last 20 for undo.
class ColoringSession {
  ColoringSession({required this.regionIds});

  static const undoLimit = 20;

  final List<String> regionIds;
  ColoringDocument document = const ColoringDocument();
  final List<ColoringDocument> _undo = [];

  bool get canUndo => _undo.isNotEmpty;

  /// Tap fill is complete once every region has a fill (FR-COL-01).
  bool get isComplete =>
      regionIds.isNotEmpty && regionIds.every(document.fills.containsKey);

  /// Fills [regionId]. Returns false when it would change nothing.
  bool fill(String regionId, Fill fill) {
    if (!regionIds.contains(regionId)) return false;
    if (document.fills[regionId] == fill) return false;
    _push();
    document = document.withFill(regionId, fill);
    return true;
  }

  /// Clears every fill; undoable.
  void clear() {
    if (document.fills.isEmpty) return;
    _push();
    document = const ColoringDocument();
  }

  bool undo() {
    if (_undo.isEmpty) return false;
    document = _undo.removeLast();
    return true;
  }

  void _push() {
    _undo.add(document);
    if (_undo.length > undoLimit) _undo.removeAt(0);
  }
}
