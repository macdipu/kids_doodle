import 'dart:math';

final _random = Random();

/// A row id: [prefix], the time in microseconds and a random tail.
///
/// The time alone is not unique: on some platforms the clock only moves
/// every millisecond or so, and two rows made in one tick (two profiles in
/// a quick test, two results saved together) would share an id.
String uniqueId(String prefix, DateTime at) =>
    '$prefix${at.toUtc().microsecondsSinceEpoch}'
    '_${_random.nextInt(1 << 30).toRadixString(36)}';
