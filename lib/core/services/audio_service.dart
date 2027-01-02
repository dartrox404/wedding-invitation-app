import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wedding_app/utils/wav_synth.dart';

import 'preferences_service.dart';

/// Centralized audio — ambient music + SFX.
///
/// Order of loading for each sound:
///   1. `assets/audio/<name>.wav` (if user added real audio)
///   2. In-memory synthesized WAV via [WavSynth]
///   3. Silent no-op (errors never crash the app)
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _sfx = AudioPlayer();
  final Map<String, Uint8List> _cache = {};

  bool _initialized = false;
  bool _musicPlaying = false;
  bool _shouldPlayMusic = false;

  // ---------------------------------------------------------------------------
  //  Init — warm up the audio cache (assets → synth fallback)
  // ---------------------------------------------------------------------------
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(0.35);
      await _sfx.setReleaseMode(ReleaseMode.stop);
      await _sfx.setVolume(0.70);
    } catch (e) {
      debugPrint('AudioService: player setup failed — $e');
    }

    // Warm cache synchronously — small delay during splash, unnoticeable.
    await _warm('assets/audio/ambient_pad.wav', WavSynth.ambientPad);
    await _warm('assets/audio/door_chime.wav', WavSynth.bell);
    await _warm('assets/audio/door_creak.wav', WavSynth.doorCreak);
  }

  Future<void> _warm(String assetPath, Uint8List Function() synth) async {
    try {
      final data = await rootBundle.load(assetPath);
      _cache[assetPath] = data.buffer.asUint8List();
    } catch (_) {
      _cache[assetPath] = synth();
    }
  }

  // ---------------------------------------------------------------------------
  //  Mute state (persisted via PreferencesService)
  // ---------------------------------------------------------------------------
  bool get isMuted => PreferencesService.instance.musicMuted;

  Future<void> setMuted(bool muted) async {
    await PreferencesService.instance.setMusicMuted(muted);
    if (muted) {
      await stopAmbientMusic();
    } else if (_shouldPlayMusic) {
      await startAmbientMusic();
    }
  }

  // ---------------------------------------------------------------------------
  //  2.1 — Ambient music (starts when invitation appears)
  // ---------------------------------------------------------------------------
  Future<void> setShouldPlayMusic(bool shouldPlay) async {
    _shouldPlayMusic = shouldPlay;
    if (shouldPlay && !isMuted) {
      await startAmbientMusic();
    } else {
      await stopAmbientMusic();
    }
  }

  Future<void> startAmbientMusic() async {
    if (isMuted || _musicPlaying) return;
    final bytes = _cache['assets/audio/ambient_pad.wav'];
    if (bytes == null) return;
    _musicPlaying = true;
    try {
      await _music.play(BytesSource(bytes));
    } catch (e) {
      debugPrint('AudioService: ambient play failed — $e');
      _musicPlaying = false;
    }
  }

  Future<void> stopAmbientMusic() async {
    if (!_musicPlaying) return;
    _musicPlaying = false;
    try {
      await _music.stop();
    } catch (e) {
      debugPrint('AudioService: ambient stop failed — $e');
    }
  }

  // ---------------------------------------------------------------------------
  //  2.2 — Door SFX (transient — always play, never muted by music toggle)
  // ---------------------------------------------------------------------------
  Future<void> playDoorCreak() async {
    final bytes = _cache['assets/audio/door_creak.wav'];
    if (bytes == null) return;
    try {
      await _sfx.stop();
      await _sfx.play(BytesSource(bytes));
    } catch (e) {
      debugPrint('AudioService: creak play failed — $e');
    }
  }

  Future<void> playDoorChime() async {
    final bytes = _cache['assets/audio/door_chime.wav'];
    if (bytes == null) return;
    try {
      await _sfx.stop();
      await _sfx.play(BytesSource(bytes));
    } catch (e) {
      debugPrint('AudioService: chime play failed — $e');
    }
  }

  Future<void> dispose() async {
    await _music.dispose();
    await _sfx.dispose();
  }
}
