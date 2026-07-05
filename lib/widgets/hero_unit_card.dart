import 'dart:async';

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../motion.dart';
import '../screens/root_shell.dart';
import '../theme.dart';
import 'access_sheet.dart';
import 'reveal_image.dart';

/// One unit the resident can access within a township. The card behaves
/// like a physical access card: fixed proportions, swipeable when the
/// household owns more than one unit in the same township (e.g. a premium
/// block and a starter block).
class UnitInfo {
  const UnitInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.hasBill,
    required this.houseImage,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final bool hasBill;

  /// Building render blended into the card's right side.
  final String houseImage;

  String get shortTitle => title.replaceAll('\n', ' ');
}

/// A real Ciputra township: one brand (logo) and one or more owned units.
/// This is the single source of truth for "location": the header's
/// "Choose Location" sheet and the unit-card pager both read the same
/// [townships] list, so they can never disagree on what's active.
class Township {
  const Township({
    required this.location,
    required this.units,
    this.logoAsset,
    this.logoText,
    this.logoOnChip = false,
  });

  final String location;
  final List<UnitInfo> units;

  /// Brand mark: an image when available, else a text wordmark.
  final String? logoAsset;
  final String? logoText;

  /// Wrap the logo in a white chip, for full-color marks that would lose
  /// contrast painted directly on the teal hero.
  final bool logoOnChip;
}

/// Real Ciputra townships, researched Jul 2026. Citra Sentul Raya has two
/// owned units in different blocks (New Park Avenue: premium; Cluster
/// Volga: entry-level) to show that a household's units within one
/// township can differ in tier; swiping between them never changes the
/// township/location itself.
const townships = [
  Township(
    location: 'Citra Sentul Raya',
    logoAsset: 'assets/images/logo_citra_sentul.png',
    units: [
      UnitInfo(
        id: 'park-avenue',
        title: 'New Park\nAvenue',
        subtitle: 'Citra Sentul Raya • AD/23',
        badge: 'UNIT OWNER',
        hasBill: true,
        houseImage: 'assets/images/hero_house.png',
      ),
      UnitInfo(
        id: 'volga',
        title: 'Cluster\nVolga',
        subtitle: 'Citra Sentul Raya • Blok L08',
        badge: 'UNIT OWNER',
        hasBill: false,
        houseImage: 'assets/images/csr_house_volga.jpg',
      ),
    ],
  ),
  Township(
    location: 'CitraGrand Cibubur CBD',
    logoAsset: 'assets/images/logo_cbd.png',
    units: [
      UnitInfo(
        id: 'achillea',
        title: 'Cluster\nAchillea',
        subtitle: 'CitraGrand Cibubur CBD • L9/12',
        badge: 'TENANT',
        hasBill: false,
        houseImage: 'assets/images/cbd_house_achillea.jpg',
      ),
    ],
  ),
  Township(
    location: 'CitraLand Surabaya',
    logoAsset: 'assets/images/logo_citraland_sby.png',
    logoOnChip: true,
    units: [
      UnitInfo(
        id: 'canna',
        title: 'Tipe Canna\nBukit Golf',
        subtitle: 'CitraLand Surabaya • B7/09',
        badge: 'UNIT OWNER',
        hasBill: false,
        houseImage: 'assets/images/sby_house_canna.jpg',
      ),
    ],
  ),
];

/// The unit currently active in [AppState] (township + unit within it).
UnitInfo activeUnitOf(AppState state) =>
    townships[state.activeTownship].units[state.activeUnit];

/// Pager of unit access cards *within one township*; switching township
/// (via the header's location sheet) mounts a fresh pager for that
/// township's own units, so units never bleed across locations.
///
/// The active card is always centered, with neighboring units (if any)
/// peeking symmetrically on both sides, including at the first/last
/// unit, where the peek is simply empty space.
class UnitCardsPager extends StatefulWidget {
  const UnitCardsPager({
    super.key,
    required this.township,
    required this.activeUnit,
    this.onUnitChanged,
  });

  final Township township;
  final int activeUnit;
  final ValueChanged<int>? onUnitChanged;

  static const _maxCardWidth = 400.0;
  static const _gap = 10.0;

  @override
  State<UnitCardsPager> createState() => _UnitCardsPagerState();
}

class _UnitCardsPagerState extends State<UnitCardsPager> {
  PageController? _controller;
  double _fraction = 0;
  late int _page = widget.activeUnit;

  // The bill strip is a flap that drops from the card once it has settled,
  // not a simultaneous pop-in with the feed skeleton below.
  bool _stripReady = false;
  Timer? _stripTimer;

  @override
  void initState() {
    super.initState();
    _stripTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _stripReady = true);
    });
  }

  @override
  void didUpdateWidget(UnitCardsPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeUnit != _page) {
      _page = widget.activeUnit;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller != null && _controller!.hasClients) {
          _controller!.animateToPage(
            widget.activeUnit,
            duration: AppDuration.base,
            curve: AppCurve.emphasized,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _stripTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  PageController _controllerFor(double fraction) {
    if (_controller == null || _fraction != fraction) {
      _controller?.dispose();
      _controller = PageController(
        viewportFraction: fraction,
        initialPage: _page,
      );
      _fraction = fraction;
    }
    return _controller!;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final units = widget.township.units;
    final active = units[_page.clamp(0, units.length - 1)];
    final showStrip = active.hasBill && !state.billPaid && _stripReady;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cardW =
            (w * 0.88).clamp(0.0, UnitCardsPager._maxCardWidth).toDouble();
        final fraction =
            ((cardW + UnitCardsPager._gap) / w).clamp(0.3, 1.0).toDouble();

        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: _controllerFor(fraction),
                clipBehavior: Clip.none,
                itemCount: units.length,
                onPageChanged: (i) {
                  setState(() => _page = i);
                  state.setActiveUnit(i);
                  widget.onUnitChanged?.call(i);
                },
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: UnitCardsPager._gap / 2),
                  child: HeroUnitCard(unit: units[i], township: widget.township),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: cardW,
                child: AnimatedSwitcher(
                  duration: AppDuration.base,
                  switchInCurve: AppCurve.enter,
                  switchOutCurve: AppCurve.exit,
                  transitionBuilder: (child, animation) => SizeTransition(
                    sizeFactor: animation,
                    alignment: Alignment.topCenter,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: showStrip
                      ? Container(
                          key: const ValueKey('bill-strip'),
                          margin: const EdgeInsets.only(top: 6),
                          decoration: BoxDecoration(
                            color: AppColors.heroSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _BillStrip(
                            onTap: () => RootShell.of(context).goToTab(2),
                          ),
                        )
                      : const SizedBox(
                          key: ValueKey('no-strip'),
                          width: double.infinity,
                        ),
                ),
              ),
            ),
            if (units.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < units.length; i++)
                      AnimatedContainer(
                        duration: AppDuration.base,
                        curve: AppCurve.emphasized,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: i == _page ? 16 : 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? AppColors.teal
                              : AppColors.teal.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// One unit access card: teal hero with blended house render, access button
/// and (when due) the bill strip.
class HeroUnitCard extends StatelessWidget {
  const HeroUnitCard({super.key, required this.unit, required this.township});

  final UnitInfo unit;
  final Township township;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Container (not a bare ClipRRect) so the card casts a soft shadow and
      // lifts off the page; children still clip to the rounded corners.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadow.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RevealImage('assets/images/hero_bg.png'),
            Positioned(
              right: 0,
              bottom: -5,
              child: ShaderMask(
                shaderCallback: (rect) => const RadialGradient(
                  center: Alignment(0.55, 0.9),
                  radius: 1.0,
                  colors: [
                    Colors.white,
                    Colors.white54,
                    Colors.transparent,
                  ],
                  stops: [0, 0.55, 0.95],
                ).createShader(rect),
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  unit.houseImage,
                  height: 161,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _TownshipLogo(township: township),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.teal,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            Text(
                              unit.badge,
                              // Caps label token scaled to the chip: never
                              // below 10px (legibility floor), tracking
                              // held at +6% of the size.
                              style: AppText.label.copyWith(
                                fontSize: 10,
                                height: 1,
                                letterSpacing: 0.6,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const HeroIcon(HeroIcons.shieldCheck,
                                size: 10, color: Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unit.title,
                            style: AppText.title1.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            unit.subtitle,
                            style:
                                AppText.footnote.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  child: PressableScale(
                    onTap: () => showAccessSheet(context, unit),
                    haptic: AppHaptic.medium,
                    pressedScale: 0.97,
                    child: Container(
                      width: double.infinity,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.ink,
                        borderRadius:
                            BorderRadius.all(Radius.circular(AppRadius.pill)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const HeroIcon(HeroIcons.qrCode,
                              style: HeroIconStyle.solid,
                              size: 20,
                              color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            'Tap to Access',
                            style:
                                AppText.caption1Em.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TownshipLogo extends StatelessWidget {
  const _TownshipLogo({required this.township});

  final Township township;

  @override
  Widget build(BuildContext context) {
    if (township.logoAsset == null) {
      return Text(
        township.logoText ?? '',
        style: AppText.caption1Em.copyWith(
          color: Colors.white,
          letterSpacing: 2.4,
        ),
      );
    }

    final image =
        Image.asset(township.logoAsset!, height: township.logoOnChip ? 22 : 20);

    if (!township.logoOnChip) return image;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: image,
    );
  }
}

class _BillStrip extends StatelessWidget {
  const _BillStrip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const HeroIcon(HeroIcons.calendarDays,
                    style: HeroIconStyle.solid,
                    size: 16,
                    color: AppColors.teal),
                const SizedBox(width: 4),
                Text(
                  '1 bill is waiting for payment',
                  style: AppText.caption1Em.copyWith(color: AppColors.teal),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  'View Bill',
                  style: AppText.caption2Em.copyWith(color: AppColors.teal),
                ),
                const HeroIcon(HeroIcons.chevronRight,
                    style: HeroIconStyle.solid,
                    size: 12,
                    color: AppColors.teal),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
