// Writes the background music loops (FR-AUD-02, ADR-045) to assets/music/.
//
// Each loop is an original, generated tune: a soft music-box melody over a
// slow bass, on a major pentatonic scale (no wrong notes, nothing tense),
// 8 bars long and seamless when looped. Mono 16-bit WAV at 16 kHz keeps a
// loop near 0.7 MB.
//
//   dart run tool/gen_music.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const sampleRate = 16000;

class Tune {
  const Tune(this.id, {required this.root, required this.bpm, this.seed = 1});

  final String id;

  /// MIDI note of the key's root (60 is middle C).
  final int root;
  final int bpm;
  final int seed;
}

const tunes = [
  Tune('home', root: 60, bpm: 92),
  Tune('abcForest', root: 62, bpm: 96, seed: 2),
  Tune('beach123', root: 65, bpm: 104, seed: 3),
  Tune('shapeMountain', root: 64, bpm: 88, seed: 4),
  Tune('colorLake', root: 67, bpm: 84, seed: 5),
  Tune('natureGarden', root: 63, bpm: 90, seed: 6),
  Tune('artStudio', root: 57, bpm: 80, seed: 7),
];

/// Major pentatonic steps above the root.
const pentatonic = [0, 2, 4, 7, 9];

/// I, V, vi, IV as roots in semitones above the key.
const progression = [0, 7, 9, 5];

double freq(num midi) => 440 * pow(2, (midi - 69) / 12).toDouble();

void main() {
  Directory('assets/music').createSync(recursive: true);
  for (final t in tunes) {
    final samples = render(t);
    File('assets/music/${t.id}.wav').writeAsBytesSync(wav(samples));
  }
  stdout.writeln('Wrote ${tunes.length} music loops to assets/music');
}

Float64List render(Tune t) {
  final rng = Random(t.seed);
  final beat = 60 / t.bpm;
  const bars = 8;
  final length = (bars * 4 * beat * sampleRate).round();
  final out = Float64List(length);

  // Adds a decaying note; the tail wraps round to the start so the loop has
  // no seam.
  void note(double start, double hz, double amp, double decay, double bright) {
    final from = (start * sampleRate).round();
    final count = (decay * 6 * sampleRate).round();
    for (var i = 0; i < count; i++) {
      final s = i / sampleRate;
      final env = min(1, s / 0.006) * exp(-s / decay);
      final v =
          sin(2 * pi * hz * s) +
          bright * 0.35 * sin(4 * pi * hz * s) +
          bright * 0.12 * sin(6 * pi * hz * s);
      out[(from + i) % length] += amp * env * v;
    }
  }

  // Scale notes over two octaves, as MIDI numbers.
  final scale = [
    for (var o = 0; o < 2; o++)
      for (final p in pentatonic) t.root + 12 * o + p,
    t.root + 24,
  ];
  var at = 5; // index into scale; starts on the upper root's neighbour
  for (var bar = 0; bar < bars; bar++) {
    final chord = progression[bar % progression.length];
    final barStart = bar * 4 * beat;
    // Bass: chord root on beats 1 and 3.
    for (final b in [0, 2]) {
      note(barStart + b * beat, freq(t.root - 24 + chord), 0.22, 0.9, 0.2);
    }
    // Melody: quarter notes, now and then two eighths; small steps.
    var b = 0.0;
    while (b < 4) {
      final eighths = rng.nextDouble() < 0.25 && b < 3;
      final steps = [-2, -1, -1, 0, 1, 1, 2];
      at = (at + steps[rng.nextInt(steps.length)]).clamp(0, scale.length - 1);
      // On the first beat, lean on a chord tone.
      if (b == 0) {
        final tones = {chord % 12, (chord + 4) % 12, (chord + 7) % 12};
        for (var d = 0; d < scale.length; d++) {
          final up = (at + d).clamp(0, scale.length - 1);
          if (tones.contains((scale[up] - t.root) % 12)) {
            at = up;
            break;
          }
        }
      }
      // The last note leads home to the root, so the loop lands softly.
      if (bar == bars - 1 && b >= 3) at = 5;
      // A rest now and then leaves room to breathe.
      if (rng.nextDouble() > 0.12) {
        note(barStart + b * beat, freq(scale[at]), 0.3, 0.45, 1);
      }
      if (eighths) {
        at = (at + (rng.nextBool() ? 1 : -1)).clamp(0, scale.length - 1);
        note(barStart + (b + 0.5) * beat, freq(scale[at]), 0.24, 0.35, 1);
      }
      b += 1;
    }
  }

  // Normalise to a calm peak.
  final peak = out.fold<double>(0, (m, v) => max(m, v.abs()));
  for (var i = 0; i < length; i++) {
    out[i] = out[i] / peak * 0.6;
  }
  return out;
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
