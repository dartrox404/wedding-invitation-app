import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wedding_app/utils/wav_synth.dart';

import 'preferences_service.dart';

/// Centralized audio — ambient music + door SFX.
///
/// If you add real files to `assets/audio/` and register them in
/// `pubspec.yaml`, the service uses them automatically:
///   • `assets/audio/ambient_pad.mp3` (or `.wav`)
///   • `assets/audio/door_chime.mp3`  (or `.wav`)
///   • `assets/audio/door_creak.mp3`  (or `.wav`)
///
/// Otherwise it falls back to the in-memory synthesized sounds.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  // Change extensions here if you prefer .wav / .m4a / .ogg
  static const String _ambientCandidate = 'audio/ambient_pad.mp3';
  static const String _chimeCandidate = 'audio/door_chime.mp3';
  static const String _creakCandidate = 'audio/door_creak.mp3';

  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _sfx = AudioPlayer();

  Uint8List? _synthAmbient;
  Uint8List? _synthChime;
  Uint8List? _synthCreak;

  String? _customAmbientAsset;
  String? _customChimeAsset;
  String? _customCreakAsset;

  bool _initialized = false;
  bool _musicPlaying = false;
  bool _shouldPlayMusic = false;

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

    // Detect custom assets (registered in pubspec.yaml under assets/audio/)
    _customAmbientAsset = await _exists('assets/$_ambientCandidate')
        ? _ambientCandidate
        : null;
    _customChimeAsset = await _exists('assets/$_chimeCandidate')
        ? _chimeCandidate
        : null;
    _customCreakAsset = await _exists('assets/$_creakCandidate')
        ? _creakCandidate
        : null;

    // Warm synth fallbacks only when custom files are absent
    if (_customAmbientAsset == null) {
      _synthAmbient = WavSynth.ambientPad();
    }
    if (_customChimeAsset == null) {
      _synthChime = WavSynth.bell();
    }
    if (_customCreakAsset == null) {
      _synthCreak = WavSynth.doorCreak();
    }
  }

  Future<bool> _exists(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  //  Mute state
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
  //  2.1 Ambient music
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
    _musicPlaying = true;
    try {
      if (_customAmbientAsset != null) {
        await _music.play(AssetSource(_customAmbientAsset!));
      } else if (_synthAmbient != null) {
        await _music.play(BytesSource(_synthAmbient!));
      }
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
  //  2.2 Door SFX
  // ---------------------------------------------------------------------------
  Future<void> playDoorCreak() async {
    try {
      await _sfx.stop();
      if (_customCreakAsset != null) {
        await _sfx.play(AssetSource(_customCreakAsset!));
      } else if (_synthCreak != null) {
        await _sfx.play(BytesSource(_synthCreak!));
      }
    } catch (e) {
      debugPrint('AudioService: creak play failed — $e');
    }
  }

  Future<void> playDoorChime() async {
    try {
      await _sfx.stop();
      if (_customChimeAsset != null) {
        await _sfx.play(AssetSource(_customChimeAsset!));
      } else if (_synthChime != null) {
        await _sfx.play(BytesSource(_synthChime!));
      }
    } catch (e) {
      debugPrint('AudioService: chime play failed — $e');
    }
  }

  Future<void> dispose() async {
    await _music.dispose();
    await _sfx.dispose();
  }
}
