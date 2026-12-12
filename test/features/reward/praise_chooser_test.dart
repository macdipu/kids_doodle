// UX audit minor 13: the reward varies its praise and never repeats the
// last line.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/features/reward/praise_chooser.dart';

void main() {
  const keys = ['praise.a', 'praise.b', 'praise.c'];

  test('never the same line twice in a row, and every line is used', () {
    final chooser = PraiseChooser(Random(7));
    String? last;
    final seen = <String>{};
    for (var i = 0; i < 200; i++) {
      final key = chooser.next(keys)!;
      expect(key, isNot(last));
      expect(keys, contains(key));
      seen.add(key);
      last = key;
    }
    expect(seen, keys.toSet());
  });

  test('one line repeats; none is silence', () {
    final chooser = PraiseChooser(Random(1));
    expect(chooser.next(['praise.a']), 'praise.a');
    expect(chooser.next(['praise.a']), 'praise.a');
    expect(chooser.next(const []), isNull);
  });
}
