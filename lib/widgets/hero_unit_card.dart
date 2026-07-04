import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../screens/root_shell.dart';
import '../theme.dart';
import 'access_sheet.dart';
import 'reveal_image.dart';

/// A unit the resident can access. The card behaves like a physical access
/// card: fixed proportions, swipeable when the user has more than one unit.
///
/// [location] ties the unit to one of the three townships in the location
/// switcher — it is the single source of truth linking "which card you're
/// on" to "which township's feed you see", so the two can never disagree.
class UnitInfo {
  const UnitInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.hasBill,
    required this.houseImage,
    required this.location,
    this.logoAsset,
    this.logoText,
    this.logoOnChip = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badge;
  final bool hasBill;
  final String location;

  /// Building render blended into the card's right side.
  final String houseImage;

  /// Brand mark: an image when available, else a text wordmark.
  final String? logoAsset;
  final String? logoText;

  /// Wrap the logo in a white chip — for full-color marks that would lose
  /// contrast painted directly on the teal hero.
  final bool logoOnChip;

  String get shortTitle => title.replaceAll('\n', ' ');
}

/// Real Ciputra townships, researched Jul 2026. Each maps 1:1 to a location
/// in the header's "Choose Location" sheet.
const units = [
  UnitInfo(
    id: 'park-avenue',
    title: 'New Park\nAvenue',
    subtitle: 'Citra Sentul Raya • AD/23',
    badge: 'UNIT OWNER',
    hasBill: true,
    houseImage: 'assets/images/hero_house.png',
    location: 'Citra Sentul Raya',
    logoAsset: 'assets/images/logo_citra_sentul.png',
  ),
  UnitInfo(
    id: 'achillea',
    title: 'Cluster\nAchillea',
    subtitle: 'CitraGrand Cibubur CBD • L9/12',
    badge: 'TENANT',
    hasBill: false,
    houseImage: 'assets/images/cbd_house_achillea.jpg',
    location: 'CitraGrand Cibubur CBD',
    logoAsset: 'assets/images/logo_cbd.png',
  ),
  UnitInfo(
    id: 'canna',
    title: 'Tipe Canna\nBukit Golf',
    subtitle: 'CitraLand Surabaya • B7/09',
    badge: 'UNIT OWNER',
    hasBill: false,
    houseImage: 'assets/images/sby_house_canna.jpg',
    location: 'CitraLand Surabaya',
    logoAsset: 'assets/images/logo_citraland_sby.png',
    logoOnChip: true,
  ),
];

int unitIndexForLocation(String location) =>
    units.indexWhere((u) => u.location == location).clamp(0, units.length - 1);

/// Pager of unit access cards. The card keeps a fixed, physical-card width;
/// on wide screens the next card peeks in from the right instead of the
/// card stretching. The bill strip belongs to the *active* unit: it slides
/// away when swiping to a unit without bills and back in when returning.
///
/// Fully controlled by [activeUnit] (owned by [AppState]) so that swiping
/// the pager and picking a location from the header sheet stay in sync
/// however the change originates.
class UnitCardsPager extends StatefulWidget {
  const UnitCardsPager({super.key, required this.activeUnit, this.onUnitChanged});

  final int activeUnit;
  final ValueChanged<int>? onUnitChanged;

  static const _maxCardWidth = 400.0;
  static const _gap = 8.0;

  @override
  State<UnitCardsPager> createState() => _UnitCardsPagerState();
}

class _UnitCardsPagerState extends State<UnitCardsPager> {
  PageController? _controller;
  double _fraction = 0;
  late int _page = widget.activeUnit;

  @override
  void didUpdateWidget(UnitCardsPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeUnit != _page) {
      _page = widget.activeUnit;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller != null && _controller!.hasClients) {
          _controller!.animateToPage(
            widget.activeUnit,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  @override
  void dispose() {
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
    final active = units[_page.clamp(0, units.length - 1)];
    final showStrip = active.hasBill && !state.billPaid;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cardW =
            (w * 0.92).clamp(0.0, UnitCardsPager._maxCardWidth).toDouble();
        final fraction =
            ((cardW + UnitCardsPager._gap) / w).clamp(0.3, 1.0).toDouble();

        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: _controllerFor(fraction),
                padEnds: false,
                clipBehavior: Clip.none,
                itemCount: units.length,
                onPageChanged: (i) {
                  setState(() => _page = i);
                  state.setActiveUnit(i);
                  widget.onUnitChanged?.call(i);
                },
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: UnitCardsPager._gap),
                  child: HeroUnitCard(unit: units[i]),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: cardW,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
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
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: i == _page ? 12 : 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? AppColors.teal
                              : AppColors.teal.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(2),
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
  const HeroUnitCard({super.key, required this.unit});

  final UnitInfo unit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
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
                      _UnitLogo(unit: unit),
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
                              style: AppText.caption2Em.copyWith(
                                fontSize: 8,
                                height: 1,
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
                            style: AppText.title2.copyWith(color: Colors.white),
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
                  child: SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton.icon(
                      onPressed: () => showAccessSheet(context, unit),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        shape: const StadiumBorder(),
                      ),
                      icon: const HeroIcon(HeroIcons.qrCode,
                          style: HeroIconStyle.solid,
                          size: 20,
                          color: Colors.white),
                      label: Text(
                        'Tap to Access',
                        style: AppText.caption1Em.copyWith(color: Colors.white),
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

class _UnitLogo extends StatelessWidget {
  const _UnitLogo({required this.unit});

  final UnitInfo unit;

  @override
  Widget build(BuildContext context) {
    if (unit.logoAsset == null) {
      return Text(
        unit.logoText ?? '',
        style: AppText.caption1Em.copyWith(
          color: Colors.white,
          letterSpacing: 2.4,
        ),
      );
    }

    final image = Image.asset(unit.logoAsset!, height: unit.logoOnChip ? 22 : 20);

    if (!unit.logoOnChip) return image;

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
