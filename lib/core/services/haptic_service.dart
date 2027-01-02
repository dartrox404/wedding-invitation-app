import 'package:flutter/services.dart';

import 'preferences_service.dart';

/// Centralized haptic feedback that respects user preferences.
class HapticService {
  HapticService._();
  static final HapticService instance = HapticService._();

  bool get _enabled => PreferencesService.instance.hapticsEnabled;
  bool get _countdownTicks => PreferencesService.instance.countdownTicks;

  // ----------------------------------------------------------------------
  //  2.3 — Interaction haptics
  // ----------------------------------------------------------------------

  /// Door tapped — strong impact.
  Future<void> doorTap() async {
    if (!_enabled) return;
    await HapticFeedback.heavyImpact();
  }

  /// Doors finished opening — medium impact.
  Future<void> doorOpened() async {
    if (!_enabled) return;
    await HapticFeedback.mediumImpact();
  }

  /// Selection / toggle / flip card — light click.
  Future<void> selection() async {
    if (!_enabled) return;
    await HapticFeedback.selectionClick();
  }

  /// Light confirmation (photo viewer, hint reveal).
  Future<void> light() async {
    if (!_enabled) return;
    await HapticFeedback.lightImpact();
  }

  /// RSVP accepted — double pulse.
  Future<void> success() async {
    if (!_enabled) return;
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
  }

  /// RSVP declined — soft single tap.
  Future<void> declined() async {
    if (!_enabled) return;
    await HapticFeedback.lightImpact();
  }

  // ----------------------------------------------------------------------
  //  2.4 — Countdown tick haptic (opt-in, respects preferences)
  // ----------------------------------------------------------------------
  Future<void> countdownTick() async {
    if (!_enabled || !_countdownTicks) return;
    await HapticFeedback.selectionClick();
  }
}
