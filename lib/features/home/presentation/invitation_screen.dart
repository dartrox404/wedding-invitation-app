import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wedding_app/app/colors.dart';
import 'package:wedding_app/core/routes/transitions.dart';
import 'package:wedding_app/core/services/audio_service.dart';
import 'package:wedding_app/core/services/haptic_service.dart';
import 'package:wedding_app/core/services/preferences_service.dart';
import 'package:wedding_app/widgets/animated_gold_name.dart';
import 'package:wedding_app/widgets/flip_card.dart';
import 'package:wedding_app/widgets/monogram.dart';
import 'package:wedding_app/widgets/petals.dart';
import 'package:wedding_app/widgets/reveal.dart';
import 'package:wedding_app/widgets/scroll_timeline.dart';
import 'package:wedding_app/widgets/settings_sheet.dart';
import 'package:wedding_app/widgets/sparkles.dart';

import 'photo_viewer.dart';

const List<String> _kMonths = [
  'JANUARY',
  'FEBRUARY',
  'MARCH',
  'APRIL',
  'MAY',
  'JUNE',
  'JULY',
  'AUGUST',
  'SEPTEMBER',
  'OCTOBER',
  'NOVEMBER',
  'DECEMBER',
];

const List<String> _kWeekdays = [
  'MONDAY',
  'TUESDAY',
  'WEDNESDAY',
  'THURSDAY',
  'FRIDAY',
  'SATURDAY',
  'SUNDAY',
];

class InvitationScreen extends StatefulWidget {
  const InvitationScreen({
    super.key,
    this.doorProgress,
    this.active = true,
    this.embedded = false,
  });

  /// Door animation progress when hosted inside [DoorScreen].
  final Animation<double>? doorProgress;

  /// Whether petals/sparkles should animate.
  final bool active;

  /// If true, screen is rendered inside DoorScreen's stack (no nested music start).
  final bool embedded;

  @override
  State<InvitationScreen> createState() => _InvitationScreenState();
}

class _InvitationScreenState extends State<InvitationScreen> {
  final ScrollController _scroll = ScrollController();
  late final DateTime _target;

  @override
  void initState() {
    super.initState();
    _target = _computeWeddingDate();
    // Start ambient music by default if this screen is opened standalone.
    if (!widget.embedded) {
      AudioService.instance.setShouldPlayMusic(true);
    }
  }

  @override
  void dispose() {
    if (!widget.embedded) {
      AudioService.instance.setShouldPlayMusic(false);
    }
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.plum,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background parallax
          AnimatedBuilder(
            animation: _scroll,
            builder: (_, child) {
              final offset = _scroll.hasClients ? _scroll.offset : 0.0;
              return Transform.scale(
                scale: 1.32,
                child: Transform.translate(
                  offset: Offset(0, offset * 0.14),
                  child: child,
                ),
              );
            },
            child: const _Background(),
          ),

          // Petals + sparkles — optimized, zero setState per frame
          PetalField(active: widget.active),
          Sparkles(active: widget.active),

          // Scrollable content
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              controller: _scroll,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: Column(
                children: [
                  // Header monogram — appears as flying seal lands (~0.76)
                  Padding(
                    padding: const EdgeInsets.only(top: 26),
                    child: AnimatedBuilder(
                      animation:
                          widget.doorProgress ?? kAlwaysCompleteAnimation,
                      builder: (_, child) {
                        final visible =
                            widget.doorProgress == null ||
                            widget.doorProgress!.value >= 0.76;
                        return Opacity(
                          opacity: visible ? 1.0 : 0.0,
                          child: child,
                        );
                      },
                      child: const Monogram(diameter: 44, showGlow: true),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Reveal(
                    trigger: _scroll,
                    offset: const Offset(0, 22),
                    child: _Header(date: _target),
                  ),
                  const SizedBox(height: 4),
                  Reveal(
                    trigger: _scroll,
                    delay: const Duration(milliseconds: 120),
                    child: _Countdown(
                      target: _target,
                      active: widget.active,
                      doorProgress: widget.doorProgress,
                      scrollController: _scroll,
                    ),
                  ),
                  const SizedBox(height: 46),
                  Reveal(
                    trigger: _scroll,
                    child: const _SectionTitle('The Celebration'),
                  ),
                  const SizedBox(height: 18),
                  Reveal(
                    trigger: _scroll,
                    delay: const Duration(milliseconds: 100),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        children: const [
                          _EventCard(
                            icon: Icons.favorite,
                            title: 'The Ceremony',
                            time: '5:00 PM',
                            place: "St. Mary's Cathedral\n12 Rosewood Avenue, Mumbai",
                          ),
                          SizedBox(height: 14),
                          _EventCard(
                            icon: Icons.celebration,
                            title: 'The Reception',
                            time: '7:30 PM',
                            place:
                                'The Grand Ballroom\n45 Marine Drive, Mumbai',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 46),
                  Reveal(
                    trigger: _scroll,
                    child: const _SectionTitle('Moments'),
                  ),
                  const SizedBox(height: 18),
                  Reveal(
                    trigger: _scroll,
                    delay: const Duration(milliseconds: 100),
                    child: const _Gallery(),
                  ),
                  const SizedBox(height: 46),
                  Reveal(
                    trigger: _scroll,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        children: [
                          const _SectionTitle('Will You Join Us?'),
                          const SizedBox(height: 18),
                          Text(
                            'Your presence would make our day complete.\nKindly respond before 1st December.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.cream.withValues(alpha: .62),
                              fontSize: 12,
                              height: 1.9,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 26),
                          _ShimmerButton(
                            label: 'RSVP',
                            onTap: () => _showRsvpSheet(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 60),
                  const _Footer(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // Scroll timeline rail
          Positioned(
            left: 4,
            top: 90,
            bottom: 90,
            width: 16,
            child: IgnorePointer(
              child: ScrollTimeline(scrollController: _scroll),
            ),
          ),

          // Settings button — last in Stack so it always receives taps
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 12),
                child: const SettingsButton(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  Date helpers
// ============================================================================
DateTime _computeWeddingDate() {
  final now = DateTime.now();
  var target = DateTime(now.year, 12, 25, 17, 0);
  if (target.isBefore(now)) {
    target = DateTime(now.year + 1, 12, 25, 17, 0);
  }
  return target;
}

String _formatDate(DateTime d) =>
    '${_kWeekdays[d.weekday - 1]} · ${d.day} ${_kMonths[d.month - 1]} ${d.year}';

// ============================================================================
//  Background
// ============================================================================
class _Background extends StatelessWidget {
  const _Background();
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2C0A1C), Color(0xFF1A0511), Color(0xFF10030A)],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -160,
          left: -80,
          right: -80,
          height: 460,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  AppColors.gold.withValues(alpha: .18),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -140,
          left: -100,
          right: -100,
          height: 420,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF8A2A52).withValues(alpha: .22),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
//  Header (monogram moved above so Hero lands cleanly)
// ============================================================================
class _Header extends StatelessWidget {
  const _Header({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
      child: Column(
        children: [
          Text(
            'TOGETHER WITH THEIR FAMILIES',
            style: TextStyle(
              color: AppColors.rose.withValues(alpha: .85),
              fontSize: 10.5,
              letterSpacing: 3.2,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          const AnimatedGoldName('Aarav'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              '&',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontFamilyFallback: const ['Times New Roman', 'serif'],
                fontSize: 30,
                fontStyle: FontStyle.italic,
                color: AppColors.gold.withValues(alpha: .85),
              ),
            ),
          ),
          const AnimatedGoldName('Meera'),
          const SizedBox(height: 22),
          const _HeartDivider(),
          const SizedBox(height: 20),
          Text(
            'REQUEST THE PLEASURE OF YOUR COMPANY\n'
            'AT THE CELEBRATION OF THEIR MARRIAGE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.cream.withValues(alpha: .66),
              fontSize: 11,
              height: 1.95,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          _DatePill(date: date),
        ],
      ),
    );
  }
}

class _HeartDivider extends StatelessWidget {
  const _HeartDivider();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 46,
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppColors.gold.withValues(alpha: .7),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Icon(
            Icons.favorite,
            size: 13,
            color: AppColors.gold.withValues(alpha: .9),
          ),
        ),
        Container(
          width: 46,
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.gold.withValues(alpha: .7),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.date});
  final DateTime date;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.gold.withValues(alpha: .5)),
        gradient: LinearGradient(
          colors: [
            AppColors.gold.withValues(alpha: .16),
            AppColors.gold.withValues(alpha: .04),
          ],
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today, size: 13, color: AppColors.gold),
          const SizedBox(width: 10),
          Text(
            _formatDate(date),
            style: const TextStyle(
              color: AppColors.cream,
              fontSize: 11.5,
              letterSpacing: 2.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  Countdown (with 2.4 tick haptic)
// ============================================================================
class _Countdown extends StatefulWidget {
  const _Countdown({
    required this.target,
    this.active = true,
    this.doorProgress,
    this.scrollController,
  });

  final DateTime target;
  final bool active;
  final Animation<double>? doorProgress;
  final ScrollController? scrollController;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final diff = widget.target.difference(DateTime.now());
    if (!mounted) return;
    final next = diff.isNegative ? Duration.zero : diff;

    if (next.inSeconds != _remaining.inSeconds) {
      final doorOpen =
          widget.doorProgress == null || widget.doorProgress!.value >= 0.72;
      final scrolledAway =
          widget.scrollController != null &&
          widget.scrollController!.hasClients &&
          widget.scrollController!.offset > 650;
      final shouldSignal =
          widget.active && doorOpen && !scrolledAway && next.inSeconds > 0;

      if (shouldSignal && PreferencesService.instance.countdownTicks) {
        AudioService.instance.playCountdownTick();
        HapticService.instance.countdownTick();
      }
    }

    setState(() => _remaining = next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Unit(
              value: _remaining.inDays.toString().padLeft(2, '0'),
              label: 'DAYS',
            ),
            const SizedBox(width: 12),
            _Unit(
              value: (_remaining.inHours % 24).toString().padLeft(2, '0'),
              label: 'HOURS',
            ),
            const SizedBox(width: 12),
            _Unit(
              value: (_remaining.inMinutes % 60).toString().padLeft(2, '0'),
              label: 'MINUTES',
            ),
            const SizedBox(width: 12),
            _Unit(
              value: (_remaining.inSeconds % 60).toString().padLeft(2, '0'),
              label: 'SECONDS',
            ),
          ],
        ),
      ),
    );
  }
}

class _Unit extends StatelessWidget {
  const _Unit({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 68,
          height: 70,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.gold.withValues(alpha: .28)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: .10),
                Colors.white.withValues(alpha: .02),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .35),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontFamilyFallback: ['Times New Roman', 'serif'],
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: AppColors.cream,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            letterSpacing: 2,
            color: AppColors.rose.withValues(alpha: .8),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ============================================================================
//  Section title
// ============================================================================
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 34,
          height: 1,
          color: AppColors.gold.withValues(alpha: .5),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            text.toUpperCase(),
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 11,
              letterSpacing: 3.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          width: 34,
          height: 1,
          color: AppColors.gold.withValues(alpha: .5),
        ),
      ],
    );
  }
}

// ============================================================================
//  Event card
// ============================================================================
class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.icon,
    required this.title,
    required this.time,
    required this.place,
  });
  final IconData icon;
  final String title;
  final String time;
  final String place;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: .22)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: .06),
            Colors.white.withValues(alpha: .015),
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.gold.withValues(alpha: .30),
                  AppColors.gold.withValues(alpha: .06),
                ],
              ),
              border: Border.all(color: AppColors.gold.withValues(alpha: .45)),
            ),
            child: Icon(icon, color: AppColors.gold, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: ['Times New Roman', 'serif'],
                    fontSize: 19,
                    color: AppColors.cream,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 12,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      time,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 11.5,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  place,
                  style: TextStyle(
                    color: AppColors.cream.withValues(alpha: .66),
                    fontSize: 12,
                    height: 1.7,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  Gallery
// ============================================================================
class _Gallery extends StatelessWidget {
  const _Gallery();

  static const List<List<Color>> _gradients = [
    [Color(0xFF5A1233), Color(0xFF8A2A52)],
    [Color(0xFF3A2A5A), Color(0xFF6A4A8A)],
    [Color(0xFF7A4A20), Color(0xFFB8862A)],
    [Color(0xFF204A4A), Color(0xFF3E7A6A)],
    [Color(0xFF4A1A2A), Color(0xFF9A3A4A)],
  ];

  static const List<IconData> _icons = [
    Icons.favorite,
    Icons.local_florist,
    Icons.camera_alt,
    Icons.celebration,
    Icons.nightlight_round,
  ];

  static const List<String> _captions = [
    'The day we met',
    'First trip together',
    'The proposal',
    'Engagement day',
    'Laughing at midnight',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _gradients.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final colors = _gradients[i];
          final url = 'https://picsum.photos/seed/wedding$i/400/600';
          return FlipCard(
            front: _GalleryFront(url: url, colors: colors, icon: _icons[i]),
            back: _GalleryBack(
              caption: _captions[i],
              colors: colors,
              onView: () {
                HapticService.instance.light();
                Navigator.of(context).push(
                  PhotoViewerRoute(
                    page: PhotoViewer(
                      imageUrl: url,
                      caption: _captions[i],
                      fallbackColors: colors,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _GalleryFront extends StatelessWidget {
  const _GalleryFront({
    required this.url,
    required this.colors,
    required this.icon,
  });
  final String url;
  final List<Color> colors;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
          child: Center(
            child: Icon(
              icon,
              size: 34,
              color: Colors.white.withValues(alpha: .35),
            ),
          ),
        ),
        Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : const SizedBox.shrink(),
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.gold.withValues(alpha: .35),
              width: 1.2,
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withValues(alpha: .35)],
              stops: const [0.55, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: .4),
              border: Border.all(color: AppColors.gold.withValues(alpha: .4)),
            ),
            child: const Icon(Icons.flip, size: 12, color: AppColors.gold),
          ),
        ),
      ],
    );
  }
}

class _GalleryBack extends StatelessWidget {
  const _GalleryBack({
    required this.caption,
    required this.colors,
    required this.onView,
  });
  final String caption;
  final List<Color> colors;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors[0].withValues(alpha: .9),
            colors[1].withValues(alpha: .7),
            AppColors.plumDark,
          ],
        ),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: .5),
          width: 1.2,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(height: 8),
          const Icon(Icons.favorite, color: AppColors.gold, size: 26),
          Expanded(
            child: Center(
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontFamilyFallback: ['Times New Roman', 'serif'],
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: AppColors.cream,
                  letterSpacing: 0.5,
                  height: 1.4,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: onView,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.gold.withValues(alpha: .6)),
                color: AppColors.gold.withValues(alpha: .12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.zoom_out_map, size: 11, color: AppColors.gold),
                  SizedBox(width: 6),
                  Text(
                    'VIEW',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  Shimmer RSVP button
// ============================================================================
class _ShimmerButton extends StatefulWidget {
  const _ShimmerButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  State<_ShimmerButton> createState() => _ShimmerButtonState();
}

class _ShimmerButtonState extends State<_ShimmerButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: Container(
        height: 58,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDeep],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: .35),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, child) {
              return ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) {
                  final w = bounds.width;
                  final x = -w + (w * 2) * _c.value;
                  final rect = Rect.fromLTWH(x, 0, w, bounds.height);
                  return LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: .65),
                      Colors.transparent,
                    ],
                    stops: const [0.42, 0.5, 0.58],
                  ).createShader(rect);
                },
                child: child,
              );
            },
            child: Center(
              child: Text(
                widget.label,
                style: const TextStyle(
                  color: Color(0xFF2B0B1E),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 4,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
//  RSVP sheet
// ============================================================================
void _showRsvpSheet(BuildContext context) {
  HapticService.instance.selection();
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => const _RsvpSheet(),
  );
}

class _RsvpSheet extends StatelessWidget {
  const _RsvpSheet();
  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(24, 14, 24, 28 + bottomInset),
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
          const SizedBox(height: 22),
          const Text(
            'Will you join us?',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontFamilyFallback: ['Times New Roman', 'serif'],
              fontSize: 24,
              color: AppColors.cream,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Kindly let us know so we can save your seat.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.cream.withValues(alpha: .6),
              fontSize: 12,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 26),
          _SheetButton(
            label: 'Joyfully Accept',
            filled: true,
            onTap: () async {
              await HapticService.instance.success();
              if (!context.mounted) return;
              final m = ScaffoldMessenger.of(context);
              Navigator.of(context).pop();
              m.showSnackBar(
                const SnackBar(
                  backgroundColor: Color(0xFF3B0C22),
                  content: Text(
                    'Thank you! We can\'t wait to celebrate with you. 💛',
                    style: TextStyle(color: AppColors.cream),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _SheetButton(
            label: 'Regretfully Decline',
            filled: false,
            onTap: () async {
              await HapticService.instance.declined();
              if (!context.mounted) return;
              final m = ScaffoldMessenger.of(context);
              Navigator.of(context).pop();
              m.showSnackBar(
                const SnackBar(
                  backgroundColor: Color(0xFF3B0C22),
                  content: Text(
                    'We\'ll miss you — thank you for letting us know.',
                    style: TextStyle(color: AppColors.cream),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 54,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: filled
              ? const LinearGradient(
                  colors: [
                    AppColors.goldLight,
                    AppColors.gold,
                    AppColors.goldDeep,
                  ],
                )
              : null,
          border: filled
              ? null
              : Border.all(color: AppColors.gold.withValues(alpha: .5)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: filled ? const Color(0xFF2B0B1E) : AppColors.gold,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
//  Footer
// ============================================================================
class _Footer extends StatelessWidget {
  const _Footer();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _HeartDivider(),
        const SizedBox(height: 16),
        Text(
          'A  &  M',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontFamilyFallback: const ['Times New Roman', 'serif'],
            fontSize: 16,
            letterSpacing: 5,
            color: AppColors.gold.withValues(alpha: .85),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Made with love',
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 2.5,
            color: AppColors.rose.withValues(alpha: .55),
          ),
        ),
      ],
    );
  }
}
