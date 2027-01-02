import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wedding_app/utils/wav_synth.dart';

import 'preferences_service.dart';

/// Centralized audio — ambient music + door SFX + countdown tick.
/// Auto-detects custom assets in `assets/audio/` and falls back to synth.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  static const String _ambientCandidate = 'audio/ambient_pad.mp3';
  static const String _chimeCandidate = 'audio/door_chime.mp3';
  static const String _creakCandidate = 'audio/door_creak.mp3';

  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _sfx = AudioPlayer();
  final AudioPlayer _tick = AudioPlayer();

  Uint8List? _synthAmbient;
  Uint8List? _synthChime;
  Uint8List? _synthCreak;
  Uint8List? _synthTick;

  String? _customAmbientAsset;
  String? _customChimeAsset;
  String? _customCreakAsset;

  bool _initialized = false;
  bool _musicPlaying = false;
  bool _shouldPlayMusic = false;

  Source? get _ambientSource {
    if (_customAmbientAsset != null) {
      return AssetSource(_customAmbientAsset!);
    }
    if (_synthAmbient != null) {
      return BytesSource(_synthAmbient!);
    }
    return null;
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    await ensureAudioContext();

    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(0.55);
      await _sfx.setReleaseMode(ReleaseMode.stop);
      await _sfx.setVolume(0.80);
      await _tick.setReleaseMode(ReleaseMode.stop);
      await _tick.setVolume(0.35);
    } catch (e) {
      debugPrint('AudioService: player setup failed — $e');
    }

    _customAmbientAsset = await _exists('assets/$_ambientCandidate')
        ? _ambientCandidate
        : null;
    _customChimeAsset = await _exists('assets/$_chimeCandidate')
        ? _chimeCandidate
        : null;
    _customCreakAsset = await _exists('assets/$_creakCandidate')
        ? _creakCandidate
        : null;

    if (_customAmbientAsset == null) _synthAmbient = WavSynth.ambientPad();
    if (_customChimeAsset == null) _synthChime = WavSynth.bell();
    if (_customCreakAsset == null) _synthCreak = WavSynth.doorCreak();
    _synthTick = WavSynth.tick();

    // Preload ambient source so the very first play is reliable.
    final ambient = _ambientSource;
    if (ambient != null) {
      try {
        await _music.setSource(ambient);
        await _music.setVolume(0.55);
      } catch (e) {
        debugPrint('AudioService: ambient preload failed — $e');
      }
    }
  }

  Future<void> ensureAudioContext() async {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
          iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
        ),
      );
    } catch (e) {
      debugPrint('AudioService: audio context failed — $e');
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

  bool get isMuted => PreferencesService.instance.musicMuted;

  Future<void> setMuted(bool muted) async {
    await PreferencesService.instance.setMusicMuted(muted);
    if (muted) {
      await stopAmbientMusic();
    } else if (_shouldPlayMusic) {
      await startAmbientMusic();
    }
  }

  Future<void> setShouldPlayMusic(bool shouldPlay) async {
    _shouldPlayMusic = shouldPlay;
    if (shouldPlay && !isMuted) {
      await startAmbientMusic();
    } else {
      await stopAmbientMusic();
    }
  }

  /// Robust start: no leading stop(), preloaded source, 3 retries.
  Future<void> startAmbientMusic() async {
    if (isMuted || _musicPlaying) return;
    final source = _ambientSource;
    if (source == null) return;

    _musicPlaying = true;

    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        await ensureAudioContext();
        await _music.setReleaseMode(ReleaseMode.loop);
        await _music.setVolume(0.55);
        await _music.play(source);
        return;
      } catch (e) {
        debugPrint('AudioService: ambient attempt $attempt failed — $e');
        await Future.delayed(Duration(milliseconds: 180 * (attempt + 1)));
      }
    }
    _musicPlaying = false;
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

  Future<void> playDoorCreak() async {
    try {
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
      if (_customChimeAsset != null) {
        await _sfx.play(AssetSource(_customChimeAsset!));
      } else if (_synthChime != null) {
        await _sfx.play(BytesSource(_synthChime!));
      }
    } catch (e) {
      debugPrint('AudioService: chime play failed — $e');
    }
  }

  Future<void> playCountdownTick() async {
    if (_synthTick == null) return;
    try {
      await _tick.play(BytesSource(_synthTick!));
    } catch (e) {
      debugPrint('AudioService: tick play failed — $e');
    }
  }

  Future<void> dispose() async {
    await _music.dispose();
    await _sfx.dispose();
    await _tick.dispose();
  }
}
