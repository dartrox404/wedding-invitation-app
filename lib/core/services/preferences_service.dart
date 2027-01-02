import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around [SharedPreferences] for persisted user settings.
class PreferencesService {
  PreferencesService._();
  static final PreferencesService instance = PreferencesService._();

  static const _kMusicMuted = 'music_muted';
  static const _kHapticsOn = 'haptics_enabled';
  static const _kCountdownTick = 'countdown_ticks';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ---- 2.5 Music mute (default: unmuted) ----
  bool get musicMuted => _prefs?.getBool(_kMusicMuted) ?? false;
  Future<void> setMusicMuted(bool v) async => _prefs?.setBool(_kMusicMuted, v);

  // ---- 2.3 Haptics master switch (default: enabled) ----
  bool get hapticsEnabled => _prefs?.getBool(_kHapticsOn) ?? true;
  Future<void> setHapticsEnabled(bool v) async =>
      _prefs?.setBool(_kHapticsOn, v);

  // ---- 2.4 Countdown tick haptic (default: OFF — opt-in) ----
  bool get countdownTicks => _prefs?.getBool(_kCountdownTick) ?? false;
  Future<void> setCountdownTicks(bool v) async =>
      _prefs?.setBool(_kCountdownTick, v);
}
