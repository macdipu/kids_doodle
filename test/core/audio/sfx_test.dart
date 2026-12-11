import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';

class FakeSfx implements SfxPlayer {
  final played = <(Sfx, double)>[];

  @override
  Future<void> play(Sfx sfx, double volume) async => played.add((sfx, volume));
}

void main() {
  test("effects play at the child's level; level 0 is silent", () {
    final player = FakeSfx();
    var level = 1.0;
    final sfx = SfxService(player, () => level)..play(Sfx.pop);
    level = 0.5;
    sfx.play(Sfx.boing);
    level = 0;
    sfx.play(Sfx.cheer);
    expect(player.played, [
      (Sfx.pop, SfxService.baseVolume),
      (Sfx.boing, 0.5 * SfxService.baseVolume),
    ]);
  });

  test('every effect is a short, audible 22 kHz mono WAV', () {
    for (final s in Sfx.values) {
      final file = File(s.asset);
      expect(file.existsSync(), isTrue, reason: s.name);
      final b = ByteData.sublistView(file.readAsBytesSync());
      expect(String.fromCharCodes(b.buffer.asUint8List(0, 4)), 'RIFF');
      expect(b.getUint16(22, Endian.little), 1, reason: 'mono');
      expect(b.getUint32(24, Endian.little), 22050);
      final seconds = (b.lengthInBytes - 44) / 2 / 22050;
      expect(seconds, lessThan(1.5), reason: s.name);
      var peak = 0;
      for (var i = 44; i < b.lengthInBytes; i += 2) {
        final v = b.getInt16(i, Endian.little).abs();
        if (v > peak) peak = v;
      }
      expect(peak, greaterThan(8000), reason: s.name);
    }
  });
}
