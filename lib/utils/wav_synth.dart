import 'dart:math' as math;
import 'dart:typed_data';

/// Generates real 16-bit PCM mono WAV byte buffers at runtime.
class WavSynth {
  static const int _sampleRate = 22050;

  static Uint8List generate({
    required double durationSec,
    required double Function(double t, double progress) sampleFn,
  }) {
    final numSamples = (durationSec * _sampleRate).round();
    final dataSize = numSamples * 2;
    final totalSize = 44 + dataSize;
    final bytes = ByteData(totalSize);

    _writeStr(bytes, 0, 'RIFF');
    bytes.setUint32(4, 36 + dataSize, Endian.little);
    _writeStr(bytes, 8, 'WAVE');

    _writeStr(bytes, 12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little);
    bytes.setUint16(20, 1, Endian.little);
    bytes.setUint16(22, 1, Endian.little);
    bytes.setUint32(24, _sampleRate, Endian.little);
    bytes.setUint32(28, _sampleRate * 2, Endian.little);
    bytes.setUint16(32, 2, Endian.little);
    bytes.setUint16(34, 16, Endian.little);

    _writeStr(bytes, 36, 'data');
    bytes.setUint32(40, dataSize, Endian.little);

    for (var i = 0; i < numSamples; i++) {
      final t = i / _sampleRate;
      final progress = i / numSamples;
      final s = sampleFn(t, progress).clamp(-1.0, 1.0);
      bytes.setInt16(44 + i * 2, (s * 32767).round(), Endian.little);
    }
    return bytes.buffer.asUint8List();
  }

  static void _writeStr(ByteData bytes, int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      bytes.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  // 2.2 — Golden bell chime
  static Uint8List bell({double baseFreq = 660, double durationSec = 1.4}) {
    return generate(
      durationSec: durationSec,
      sampleFn: (t, progress) {
        final env = math.pow(1 - progress, 2.0).toDouble();
        final attack = math.min(1.0, t * 40);
        final f1 = math.sin(2 * math.pi * baseFreq * t);
        final f2 = math.sin(2 * math.pi * baseFreq * 2.76 * t) * 0.35;
        final f3 = math.sin(2 * math.pi * baseFreq * 5.40 * t) * 0.15;
        final shimmer = math.sin(2 * math.pi * baseFreq * 1.005 * t) * 0.20;
        return (f1 + f2 + f3 + shimmer) * env * attack * 0.50;
      },
    );
  }

  // 2.2 — Door creak / whoosh
  static Uint8List doorCreak({double durationSec = 0.9}) {
    final rng = math.Random(7);
    return generate(
      durationSec: durationSec,
      sampleFn: (t, progress) {
        final env = math.pow(1 - progress, 1.8).toDouble();
        final attack = math.min(1.0, t * 30);
        final freq = 220 - progress * 90;
        final phase = 2 * math.pi * (freq * t + progress * progress * 80);
        final low = math.sin(phase) * 0.55;
        final sub = math.sin(phase * 0.5) * 0.35;
        final noise = (rng.nextDouble() - 0.5) * 0.06;
        return (low + sub + noise) * env * attack * 0.45;
      },
    );
  }

  // 2.1 — Warm audible ambient pad (Fmaj7, seamless 8s loop)
  static Uint8List ambientPad({
    double durationSec = 8.0,
    double baseFreq = 174.61,
  }) {
    return generate(
      durationSec: durationSec,
      sampleFn: (t, progress) {
        final lfo = 0.72 + 0.28 * math.sin(2 * math.pi * 0.125 * t);
        final f1 = math.sin(2 * math.pi * baseFreq * 1.00 * t) * 0.30;
        final f2 = math.sin(2 * math.pi * baseFreq * 1.2599 * t) * 0.22;
        final f3 = math.sin(2 * math.pi * baseFreq * 1.4983 * t) * 0.20;
        final f4 = math.sin(2 * math.pi * baseFreq * 1.8877 * t) * 0.14;
        final f5 = math.sin(2 * math.pi * baseFreq * 2.00 * t) * 0.12;
        final fadeIn = math.min(1.0, progress * 18);
        final fadeOut = math.min(1.0, (1 - progress) * 18);
        return (f1 + f2 + f3 + f4 + f5) * lfo * fadeIn * fadeOut * 0.85;
      },
    );
  }

  // 2.4 — Soft woodblock-like countdown tick
  static Uint8List tick({double durationSec = 0.07}) {
    return generate(
      durationSec: durationSec,
      sampleFn: (t, progress) {
        final env = math.pow(1 - progress, 3.5).toDouble();
        final attack = math.min(1.0, t * 300);
        final body = math.sin(2 * math.pi * (980 - progress * 300) * t) * 0.6;
        final click =
            math.sin(2 * math.pi * 2200 * t) *
            0.25 *
            math.pow(1 - progress, 7.0);
        return (body + click) * env * attack * 0.55;
      },
    );
  }
}
