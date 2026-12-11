import 'dart:ui';

/// How a region is filled: a solid colour, a rainbow or glitter (FR-COL-07),
/// or a pattern (FR-COL-06).
sealed class Fill {
  const Fill();

  Map<String, dynamic> toJson();

  /// Returns null for an unknown type, so a document saved by a newer app
  /// still loads (that region is simply left unfilled).
  static Fill? fromJson(Map<String, dynamic> json) => switch (json['type']) {
    'solid' when json['color'] is int => SolidFill(Color(json['color'] as int)),
    'rainbow' => const RainbowFill(),
    'glitter' when json['color'] is int && json['seed'] is int => GlitterFill(
      Color(json['color'] as int),
      json['seed'] as int,
    ),
    'pattern' when json['color'] is int => switch (PatternKind.values
        .asNameMap()[json['kind']]) {
      final kind? => PatternFill(Color(json['color'] as int), kind),
      null => null,
    },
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

/// Rainbow bands across the region, left to right.
class RainbowFill extends Fill {
  const RainbowFill();

  @override
  Map<String, dynamic> toJson() => {'type': 'rainbow'};

  @override
  bool operator ==(Object other) => other is RainbowFill;

  @override
  int get hashCode => (RainbowFill).hashCode;
}

/// A colour with sparkles. The sparkles come from [seed], so a page redraws
/// (and its thumbnail renders) exactly the same every time.
class GlitterFill extends Fill {
  const GlitterFill(this.color, this.seed);

  final Color color;
  final int seed;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'glitter',
    'color': color.toARGB32(),
    'seed': seed,
  };

  /// The seed is left out: glitter again on glittered paint changes
  /// nothing.
  @override
  bool operator ==(Object other) =>
      other is GlitterFill && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

/// The patterns a region can be filled with (FR-COL-06).
enum PatternKind { stripes, dots, checks, waves }

/// A pattern in [color] over a pale tint of it.
class PatternFill extends Fill {
  const PatternFill(this.color, this.kind);

  final Color color;
  final PatternKind kind;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'pattern',
    'kind': kind.name,
    'color': color.toARGB32(),
  };

  @override
  bool operator ==(Object other) =>
      other is PatternFill && other.color == color && other.kind == kind;

  @override
  int get hashCode => Object.hash(color, kind);
}

/// A brush stroke (FR-COL-02, FR-COL-03). Points and width are in page
/// units.
class PaintStroke {
  const PaintStroke({
    required this.regionId,
    required this.color,
    required this.width,
    required this.points,
  });

  /// Returns null if the stroke is malformed, so one bad stroke never stops
  /// a saved page from loading.
  static PaintStroke? fromJson(Map<String, dynamic> json) {
    final region = json['region'];
    final color = json['color'];
    final width = json['width'];
    final raw = json['points'];
    if ((region != null && region is! String) ||
        color is! int ||
        width is! num ||
        raw is! List) {
      return null;
    }
    if (raw.length < 2 || raw.length.isOdd || raw.any((v) => v is! num)) {
      return null;
    }
    final values = raw.cast<num>();
    return PaintStroke(
      regionId: region as String?,
      color: Color(color),
      width: width.toDouble(),
      points: [
        for (var i = 0; i < values.length; i += 2)
          Offset(values[i].toDouble(), values[i + 1].toDouble()),
      ],
    );
  }

  /// The region the stroke started in, which clips it (brush inside the
  /// lines); null for free paint, which only the page edge clips.
  final String? regionId;
  final Color color;
  final double width;
  final List<Offset> points;

  Map<String, dynamic> toJson() => {
    'region': ?regionId,
    'color': color.toARGB32(),
    'width': width,
    // Flat x, y list rounded to 0.1 page units keeps saves small.
    'points': [
      for (final p in points) ...[_round(p.dx), _round(p.dy)],
    ],
  };

  static double _round(double v) => (v * 10).roundToDouble() / 10;
}

/// A sticker on the page (FR-COL-06): one of the shape stickers, placed at
/// [center] with [size] and [rotation] (radians). Page units.
class StickerPlacement {
  const StickerPlacement({
    required this.shape,
    required this.center,
    required this.size,
    this.rotation = 0,
  });

  /// Returns null if malformed, so one bad sticker never stops a saved page
  /// from loading.
  static StickerPlacement? fromJson(Map<String, dynamic> json) {
    final shape = json['shape'];
    final x = json['x'];
    final y = json['y'];
    final size = json['size'];
    final rotation = json['rot'] ?? 0;
    if (shape is! String ||
        x is! num ||
        y is! num ||
        size is! num ||
        rotation is! num ||
        size <= 0) {
      return null;
    }
    return StickerPlacement(
      shape: shape,
      center: Offset(x.toDouble(), y.toDouble()),
      size: size.toDouble(),
      rotation: rotation.toDouble(),
    );
  }

  /// A name from `stickerShapes` (`lib/core/shapes/shape_paths.dart`).
  final String shape;
  final Offset center;
  final double size;
  final double rotation;

  StickerPlacement copyWith({Offset? center, double? size, double? rotation}) =>
      StickerPlacement(
        shape: shape,
        center: center ?? this.center,
        size: size ?? this.size,
        rotation: rotation ?? this.rotation,
      );

  Map<String, dynamic> toJson() => {
    'shape': shape,
    'x': _round(center.dx),
    'y': _round(center.dy),
    'size': _round(size),
    if (rotation != 0) 'rot': (rotation * 1000).roundToDouble() / 1000,
  };

  static double _round(double v) => (v * 10).roundToDouble() / 10;

  @override
  bool operator ==(Object other) =>
      other is StickerPlacement &&
      other.shape == shape &&
      other.center == center &&
      other.size == size &&
      other.rotation == rotation;

  @override
  int get hashCode => Object.hash(shape, center, size, rotation);
}

/// Immutable snapshot of a page's fills, brush strokes and stickers.
class ColoringDocument {
  const ColoringDocument([
    this.fills = const {},
    this.strokes = const [],
    this.stickers = const [],
  ]);

  /// Loads a saved document, dropping fills, strokes and stickers it does
  /// not understand.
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
    final rawStrokes = json['strokes'];
    final strokes = <PaintStroke>[
      if (rawStrokes is List)
        for (final s in rawStrokes)
          if (s is Map<String, dynamic>) ?PaintStroke.fromJson(s),
    ];
    final rawStickers = json['stickers'];
    final stickers = <StickerPlacement>[
      if (rawStickers is List)
        for (final s in rawStickers)
          if (s is Map<String, dynamic>) ?StickerPlacement.fromJson(s),
    ];
    return ColoringDocument(fills, strokes, stickers);
  }

  final Map<String, Fill> fills;
  final List<PaintStroke> strokes;

  /// Drawn in order, later ones on top.
  final List<StickerPlacement> stickers;

  ColoringDocument withFill(String regionId, Fill fill) =>
      ColoringDocument({...fills, regionId: fill}, strokes, stickers);

  ColoringDocument withStroke(PaintStroke stroke) =>
      ColoringDocument(fills, [...strokes, stroke], stickers);

  ColoringDocument withStickers(List<StickerPlacement> stickers) =>
      ColoringDocument(fills, strokes, stickers);

  /// Keeps only what belongs to [regionIds] (a page whose regions changed).
  /// Stickers belong to the page, not a region, so they all stay.
  ColoringDocument onlyRegions(List<String> regionIds) => ColoringDocument(
    {
      for (final e in fills.entries)
        if (regionIds.contains(e.key)) e.key: e.value,
    },
    [
      for (final s in strokes)
        if (s.regionId == null || regionIds.contains(s.regionId)) s,
    ],
    stickers,
  );

  int get filledCount => fills.length;

  bool get isEmpty => fills.isEmpty && strokes.isEmpty && stickers.isEmpty;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'fills': {for (final e in fills.entries) e.key: e.value.toJson()},
    if (strokes.isNotEmpty) 'strokes': [for (final s in strokes) s.toJson()],
    if (stickers.isNotEmpty) 'stickers': [for (final s in stickers) s.toJson()],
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

  /// Fills [regionId], covering any brush strokes in it (the bucket paints
  /// the whole region; undo brings them back). Returns false when it would
  /// change nothing.
  bool fill(String regionId, Fill fill) {
    if (!regionIds.contains(regionId)) return false;
    final painted = document.strokes.any((s) => s.regionId == regionId);
    if (document.fills[regionId] == fill && !painted) return false;
    _push();
    document = ColoringDocument(
      {...document.fills, regionId: fill},
      [
        for (final s in document.strokes)
          if (s.regionId != regionId) s,
      ],
      document.stickers,
    );
    return true;
  }

  /// Adds a brush stroke (free paint has no region). Returns false for an
  /// unknown region or a stroke with no points.
  bool addStroke(PaintStroke stroke) {
    final region = stroke.regionId;
    if ((region != null && !regionIds.contains(region)) ||
        stroke.points.isEmpty) {
      return false;
    }
    _push();
    document = document.withStroke(stroke);
    return true;
  }

  /// Puts a new sticker on top of the others; undoable. Always true.
  bool placeSticker(StickerPlacement sticker) {
    _push();
    document = document.withStickers([...document.stickers, sticker]);
    return true;
  }

  /// Moves, resizes or turns sticker [index] (one undo step per gesture).
  /// Returns false for an unknown index or no change.
  bool updateSticker(int index, StickerPlacement sticker) {
    if (index < 0 || index >= document.stickers.length) return false;
    if (document.stickers[index] == sticker) return false;
    _push();
    document = document.withStickers([...document.stickers]..[index] = sticker);
    return true;
  }

  /// Takes sticker [index] off the page; undoable.
  bool removeSticker(int index) {
    if (index < 0 || index >= document.stickers.length) return false;
    _push();
    document = document.withStickers([...document.stickers]..removeAt(index));
    return true;
  }

  /// Magic reveal finished: the page becomes [fills] (known regions only),
  /// replacing what was there; undoable.
  void reveal(Map<String, Fill> fills) {
    _push();
    document = ColoringDocument({
      for (final e in fills.entries)
        if (regionIds.contains(e.key)) e.key: e.value,
    });
  }

  /// Clears every fill, stroke and sticker; undoable.
  void clear() {
    if (document.isEmpty) return;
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
