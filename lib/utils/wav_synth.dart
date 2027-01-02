import 'dart:math' as math;
import 'dart:typed_data';

/// Generates real 16-bit PCM mono WAV byte buffers at runtime.
/// Works entirely in memory — no files, no downloads.
class WavSynth {
  static const int _sampleRate = 22050;

  /// Core WAV writer: converts a per-sample callback into RIFF/WAVE bytes.
  static Uint8List generate({
    required double durationSec,
    required double Function(double t, double progress) sampleFn,
  }) {
    final numSamples = (durationSec * _sampleRate).round();
    final dataSize = numSamples * 2;
    final totalSize = 44 + dataSize;
    final bytes = ByteData(totalSize);

    // ---- RIFF header ----
    _writeStr(bytes, 0, 'RIFF');
    bytes.setUint32(4, 36 + dataSize, Endian.little);
    _writeStr(bytes, 8, 'WAVE');

    // ---- fmt chunk ----
    _writeStr(bytes, 12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little); // chunk size
    bytes.setUint16(20, 1, Endian.little); // PCM
    bytes.setUint16(22, 1, Endian.little); // mono
    bytes.setUint32(24, _sampleRate, Endian.little); // sample rate
    bytes.setUint32(28, _sampleRate * 2, Endian.little); // byte rate
    bytes.setUint16(32, 2, Endian.little); // block align
    bytes.setUint16(34, 16, Endian.little); // bits per sample

    // ---- data chunk ----
    _writeStr(bytes, 36, 'data');
    bytes.setUint32(40, dataSize, Endian.little);

    // ---- samples ----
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

  // ==========================================================================
  //  2.2 — Golden bell chime (harmonic bell partials)
  // ==========================================================================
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
        return (f1 + f2 + f3 + shimmer) * env * attack * 0.45;
      },
    );
  }

  // ==========================================================================
  //  2.2 — Door creak / whoosh (downward sweep + subtle noise)
  // ==========================================================================
  static Uint8List doorCreak({double durationSec = 0.9}) {
    final rng = math.Random(7); // deterministic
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
        return (low + sub + noise) * env * attack * 0.4;
      },
    );
  }

  // ==========================================================================
  //  2.1 — Ambient pad (F-minor chord, seamless 8 s loop)
  // ==========================================================================
  static Uint8List ambientPad({
    double durationSec = 8.0,
    double baseFreq = 220,
  }) {
    return generate(
      durationSec: durationSec,
      sampleFn: (t, progress) {
        // LFO at 0.125 Hz = exactly 1 cycle in 8 s → seamless loop
        final lfo = 0.65 + 0.35 * math.sin(2 * math.pi * 0.125 * t);
        final f1 = math.sin(2 * math.pi * baseFreq * 1.00 * t) * 0.22;
        final f2 = math.sin(2 * math.pi * baseFreq * 1.20 * t) * 0.16;
        final f3 = math.sin(2 * math.pi * baseFreq * 1.50 * t) * 0.14;
        final f4 = math.sin(2 * math.pi * baseFreq * 2.00 * t) * 0.10;
        final f5 = math.sin(2 * math.pi * baseFreq * 2.40 * t) * 0.08;
        // Short fades so the loop point is silent (no click)
        final fadeIn = math.min(1.0, progress * 20);
        final fadeOut = math.min(1.0, (1 - progress) * 20);
        return (f1 + f2 + f3 + f4 + f5) * lfo * fadeIn * fadeOut * 0.5;
      },
    );
  }
}
