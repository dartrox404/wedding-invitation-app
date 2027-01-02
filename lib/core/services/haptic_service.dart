import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

import 'preferences_service.dart';

/// Centralized haptics using the [Vibration] plugin (explicit Vibrator API
/// with VIBRATE permission — works even when system touch haptics are off).
/// Falls back to Flutter's [HapticFeedback] if no vibrator is available.
class HapticService {
  HapticService._();
  static final HapticService instance = HapticService._();

  bool? _hasVibratorCache;

  bool get _enabled => PreferencesService.instance.hapticsEnabled;

  Future<bool> _hasVibrator() async {
    if (_hasVibratorCache != null) return _hasVibratorCache!;
    try {
      final result = await Vibration.hasVibrator();
      _hasVibratorCache = result == true;
    } catch (_) {
      _hasVibratorCache = false;
    }
    return _hasVibratorCache!;
  }

  Future<void> _vibrate({int duration = 40, List<int>? pattern}) async {
    if (!_enabled) return;
    try {
      if (await _hasVibrator()) {
        if (pattern != null) {
          await Vibration.vibrate(pattern: pattern);
        } else {
          await Vibration.vibrate(duration: duration);
        }
        return;
      }
    } catch (_) {}
    await HapticFeedback.mediumImpact();
  }

  // 2.3 — Interaction haptics
  Future<void> doorTap() => _vibrate(duration: 90);
  Future<void> doorOpened() => _vibrate(duration: 55);
  Future<void> selection() => _vibrate(duration: 25);
  Future<void> light() => _vibrate(duration: 30);
  Future<void> declined() => _vibrate(duration: 40);

  /// RSVP accepted — double pulse.
  Future<void> success() async {
    if (!_enabled) return;
    try {
      if (await _hasVibrator()) {
        await Vibration.vibrate(pattern: [0, 60, 80, 120]);
        return;
      }
    } catch (_) {}
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
  }

  // 2.4 — Countdown tick haptic (opt-in via preference, on by default)
  Future<void> countdownTick() async {
    if (!_enabled || !PreferencesService.instance.countdownTicks) return;
    try {
      if (await _hasVibrator()) {
        await Vibration.vibrate(duration: 15);
        return;
      }
    } catch (_) {}
    await HapticFeedback.selectionClick();
  }
}
