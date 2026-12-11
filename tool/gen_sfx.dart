// Writes the sound effects (UX_GUIDELINES "SFX library", ADR-049) to
// assets/sfx/: pop, sparkle, boing, snap, cheer and click. All are
// synthesised here, so they are original and small (22 kHz mono WAV).
//
//   dart run tool/gen_sfx.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const sampleRate = 22050;

void main() {
  Directory('assets/sfx').createSync(recursive: true);
  final sounds = {
    'pop': pop(),
    'sparkle': sparkle(),
    'boing': boing(),
    'snap': snap(),
    'cheer': cheer(),
    'click': click(),
  };
  for (final MapEntry(key: id, value: s) in sounds.entries) {
    File('assets/sfx/$id.wav').writeAsBytesSync(wav(normalise(s, 0.7)));
  }
  stdout.writeln('Wrote ${sounds.length} sound effects to assets/sfx');
}

Float64List buffer(double seconds) =>
    Float64List((seconds * sampleRate).round());

/// A bell-like note added to [out] at [start] seconds.
void bell(Float64List out, double start, double hz, double amp, double decay) {
  final from = (start * sampleRate).round();
  for (var i = 0; from + i < out.length; i++) {
    final t = i / sampleRate;
    final env = min(1, t / 0.003) * exp(-t / decay);
    out[from + i] +=
        amp * env * (sin(2 * pi * hz * t) + 0.3 * sin(2 * pi * hz * 2.01 * t));
  }
}

/// A bubble pop: a fast downward chirp with a tiny breath of noise.
Float64List pop() {
  final out = buffer(0.12);
  final rng = Random(1);
  var phase = 0.0;
  for (var i = 0; i < out.length; i++) {
    final t = i / sampleRate;
    final hz = 300 + 900 * exp(-t / 0.02);
    phase += 2 * pi * hz / sampleRate;
    final env = min(1, t / 0.002) * exp(-t / 0.03);
    out[i] = env * (sin(phase) + 0.15 * (rng.nextDouble() * 2 - 1));
  }
  return out;
}

/// Twinkles: high bell notes on a pentatonic scale, one after another.
Float64List sparkle() {
  final out = buffer(0.7);
  const notes = [2093.0, 2349.3, 2637.0, 3136.0, 3520.0, 4186.0];
  for (var k = 0; k < notes.length; k++) {
    bell(out, k * 0.06, notes[k], 0.5, 0.12);
  }
  return out;
}

/// A soft spring: a low wobbling tone that sinks. Used for "try again",
/// so it is gentle, never harsh.
Float64List boing() {
  final out = buffer(0.4);
  var phase = 0.0;
  for (var i = 0; i < out.length; i++) {
    final t = i / sampleRate;
    final hz = (240 - 120 * t / 0.4) * (1 + 0.08 * sin(2 * pi * 14 * t));
    phase += 2 * pi * hz / sampleRate;
    final env = min(1, t / 0.01) * exp(-t / 0.15);
    out[i] = env * sin(phase);
  }
  return out;
}

/// A piece clicking into place: a short bright blip on a woody knock.
Float64List snap() {
  final out = buffer(0.15);
  for (var i = 0; i < out.length; i++) {
    final t = i / sampleRate;
    out[i] =
        exp(-t / 0.01) * sin(2 * pi * 180 * t) * 0.8 +
        exp(-t / 0.04) * sin(2 * pi * 1320 * t) * 0.6;
  }
  return out;
}

/// Well done: a rising major arpeggio ending in a held chord, with
/// twinkles on top.
Float64List cheer() {
  final out = buffer(1.4);
  const arpeggio = [523.3, 659.3, 784.0, 1046.5];
  for (var k = 0; k < arpeggio.length; k++) {
    bell(out, k * 0.11, arpeggio[k], 0.5, 0.25);
  }
  for (final hz in arpeggio) {
    bell(out, 0.44, hz, 0.3, 0.45);
  }
  for (var k = 0; k < 5; k++) {
    bell(out, 0.5 + k * 0.08, 2093.0 * pow(1.12, k), 0.15, 0.1);
  }
  return out;
}

/// A tiny tick for taps.
Float64List click() {
  final out = buffer(0.04);
  for (var i = 0; i < out.length; i++) {
    final t = i / sampleRate;
    out[i] = exp(-t / 0.006) * sin(2 * pi * 1900 * t);
  }
  return out;
}

Float64List normalise(Float64List s, double peak) {
  final top = s.fold<double>(0, (m, v) => max(m, v.abs()));
  return Float64List.fromList([for (final v in s) v / top * peak]);
}

Uint8List wav(Float64List samples) {
  final data = ByteData(44 + samples.length * 2);
  void ascii(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(44 + i * 2, (samples[i] * 32767).round(), Endian.little);
  }
  return data.buffer.asUint8List();
}
