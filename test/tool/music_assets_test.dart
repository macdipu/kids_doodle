import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

/// Every tune the music director can ask for is bundled, is a 16 kHz mono
/// PCM WAV and is neither silent nor clipped.
void main() {
  test('music loops exist and are valid', () {
    for (final id in ['home', for (final w in WorldId.values) w.name]) {
      final file = File('assets/music/$id.wav');
      expect(file.existsSync(), isTrue, reason: id);
      final b = ByteData.sublistView(file.readAsBytesSync());
      expect(String.fromCharCodes(b.buffer.asUint8List(0, 4)), 'RIFF');
      expect(b.getUint16(22, Endian.little), 1, reason: 'mono');
      expect(b.getUint32(24, Endian.little), 16000);
      var peak = 0;
      for (var i = 44; i < b.lengthInBytes; i += 2) {
        final v = b.getInt16(i, Endian.little).abs();
        if (v > peak) peak = v;
      }
      expect(peak, greaterThan(8000), reason: id);
      expect(peak, lessThan(32767), reason: id);
    }
  });
}
