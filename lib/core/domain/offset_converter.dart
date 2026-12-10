import 'dart:ui';

import 'package:json_annotation/json_annotation.dart';

/// Stroke points are stored as `[x, y]` pairs normalised to 0..1.
class OffsetListConverter
    implements JsonConverter<List<Offset>, List<dynamic>> {
  const OffsetListConverter();

  @override
  List<Offset> fromJson(List<dynamic> json) => [
    for (final p in json)
      Offset(
        ((p as List<dynamic>)[0] as num).toDouble(),
        (p[1] as num).toDouble(),
      ),
  ];

  @override
  List<dynamic> toJson(List<Offset> object) => [
    for (final o in object) [o.dx, o.dy],
  ];
}
