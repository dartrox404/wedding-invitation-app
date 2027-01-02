import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';
import 'package:wedding_app/core/services/audio_service.dart';
import 'package:wedding_app/core/services/haptic_service.dart';
import 'package:wedding_app/core/services/preferences_service.dart';

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open preferences',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () async {
            await HapticService.instance.selection();
            if (!context.mounted) return;
            _showSettingsSheet(context);
          },
          child: Ink(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: .42),
              border: Border.all(color: AppColors.gold.withValues(alpha: .40)),
            ),
            child: const Icon(
              Icons.tune_rounded,
              color: AppColors.gold,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}

void _showSettingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet();

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  late bool _musicOn;
  late bool _hapticsOn;
  late bool _countdownTicks;

  @override
  void initState() {
    super.initState();
    final prefs = PreferencesService.instance;
    _musicOn = !prefs.musicMuted;
    _hapticsOn = prefs.hapticsEnabled;
    _countdownTicks = prefs.countdownTicks;
  }

  Future<void> _toggleMusic(bool v) async {
    HapticService.instance.selection();
    setState(() => _musicOn = v);
    await AudioService.instance.setMuted(!v);
  }

  Future<void> _toggleHaptics(bool v) async {
    HapticService.instance.selection();
    setState(() => _hapticsOn = v);
    await PreferencesService.instance.setHapticsEnabled(v);
  }

  Future<void> _toggleCountdown(bool v) async {
    HapticService.instance.selection();
    setState(() => _countdownTicks = v);
    await PreferencesService.instance.setCountdownTicks(v);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
      decoration: BoxDecoration(
        color: const Color(0xFF230814),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: AppColors.gold.withValues(alpha: .25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: .35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Preferences',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: 22,
              color: AppColors.cream,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Customize your experience',
            style: TextStyle(
              color: AppColors.cream.withValues(alpha: .55),
              fontSize: 11,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 22),

          _ToggleRow(
            icon: Icons.music_note_rounded,
            title: 'Ambient Music',
            subtitle: 'Soft looping pad during the invitation',
            value: _musicOn,
            onChanged: _toggleMusic,
          ),
          const _Divider(),
          _ToggleRow(
            icon: Icons.vibration_rounded,
            title: 'Haptic Feedback',
            subtitle: 'Feel every interaction',
            value: _hapticsOn,
            onChanged: _toggleHaptics,
          ),
          const _Divider(),
          _ToggleRow(
            icon: Icons.timer_outlined,
            title: 'Countdown Ticks',
            subtitle: 'Subtle tick sound & vibration each second',
            value: _countdownTicks,
            onChanged: _toggleCountdown,
          ),

          const SizedBox(height: 22),
          Text(
            'Your choices are saved on this device.',
            style: TextStyle(
              color: AppColors.cream.withValues(alpha: .35),
              fontSize: 10,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              AppColors.gold.withValues(alpha: .22),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.gold.withValues(alpha: .24),
                  AppColors.gold.withValues(alpha: .05),
                ],
              ),
              border: Border.all(color: AppColors.gold.withValues(alpha: .35)),
            ),
            child: Icon(icon, color: AppColors.gold, size: 17),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.cream,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.cream.withValues(alpha: .55),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _GoldSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Custom luxury switch — works on every Flutter 3.x SDK.
class _GoldSwitch extends StatelessWidget {
  const _GoldSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 52,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: value
              ? AppColors.gold.withValues(alpha: .35)
              : Colors.black.withValues(alpha: .40),
          border: Border.all(
            color: value
                ? AppColors.gold
                : AppColors.gold.withValues(alpha: .25),
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: value
                  ? const LinearGradient(
                      colors: [AppColors.goldLight, AppColors.gold],
                    )
                  : LinearGradient(
                      colors: [
                        AppColors.cream.withValues(alpha: .65),
                        AppColors.cream.withValues(alpha: .40),
                      ],
                    ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .35),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
