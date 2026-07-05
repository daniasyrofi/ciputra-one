import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../motion.dart';
import '../theme.dart';
import '../widgets/access_sheet.dart';
import '../widgets/hero_unit_card.dart';
import 'bills_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'inbox_screen.dart';

/// App scaffold: tab body + custom bottom nav with the raised Access button.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => RootShellState();

  static RootShellState of(BuildContext context) =>
      context.findAncestorStateOfType<RootShellState>()!;
}

class RootShellState extends State<RootShell>
    with SingleTickerProviderStateMixin {
  int _tab = 0;

  /// Soft fade + rise replayed on the incoming tab body. Starts settled:
  /// the app's opening moment belongs to the home screen's own entrance
  /// choreography, not to a tab transition layered on top of it.
  late final AnimationController _tabEnter = AnimationController(
    vsync: this,
    duration: AppDuration.base,
    value: 1,
  );

  void goToTab(int index) {
    if (index == _tab) return;
    setState(() => _tab = index);
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _tabEnter.value = 1;
    } else {
      _tabEnter.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _tabEnter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final navHeight = 72.0 + (bottomInset > 0 ? bottomInset : 16.0);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _tabEnter,
              builder: (context, child) {
                final t = AppCurve.enter.transform(_tabEnter.value);
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 8),
                    child: child,
                  ),
                );
              },
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: IndexedStack(
                  index: _tab,
                  children: [
                    HomeScreen(bottomPadding: navHeight),
                    ExploreScreen(bottomPadding: navHeight),
                    BillsScreen(bottomPadding: navHeight),
                    InboxScreen(bottomPadding: navHeight),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomNav(
              current: _tab,
              navHeight: navHeight,
              onSelect: goToTab,
              onAccess: () =>
                  showAccessSheet(context, activeUnitOf(AppScope.of(context))),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.current,
    required this.navHeight,
    required this.onSelect,
    required this.onAccess,
  });

  final int current;
  final double navHeight;
  final ValueChanged<int> onSelect;
  final VoidCallback onAccess;

  @override
  Widget build(BuildContext context) {
    const raise = 22.0;
    const itemAreaHeight = 70.0;
    return SizedBox(
      height: navHeight + raise,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: raise,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                border: const Border(top: BorderSide(color: AppColors.line)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 4,
            right: 4,
            top: 0,
            height: raise + itemAreaHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _NavItem(
                  icon: HeroIcons.homeModern,
                  label: 'Home',
                  active: current == 0,
                  topPadding: raise + 12,
                  onTap: () => onSelect(0),
                ),
                _NavItem(
                  icon: HeroIcons.globeAlt,
                  label: 'Explore',
                  active: current == 1,
                  topPadding: raise + 12,
                  onTap: () => onSelect(1),
                ),
                _AccessNavItem(onTap: onAccess),
                _NavItem(
                  icon: HeroIcons.documentText,
                  label: 'Bills',
                  active: current == 2,
                  topPadding: raise + 12,
                  onTap: () => onSelect(2),
                ),
                _NavItem(
                  icon: HeroIcons.chatBubbleBottomCenterText,
                  label: 'Inbox',
                  active: current == 3,
                  topPadding: raise + 12,
                  onTap: () => onSelect(3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccessNavItem extends StatelessWidget {
  const _AccessNavItem({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        haptic: AppHaptic.medium,
        pressedScale: 0.93,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.navy,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.30),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Center(
                child: HeroIcon(
                  HeroIcons.qrCode,
                  style: HeroIconStyle.solid,
                  size: 25,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Access',
              maxLines: 1,
              style: AppText.footnoteEm.copyWith(color: AppColors.navy),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.topPadding,
    required this.onTap,
  });

  final HeroIcons icon;
  final String label;
  final bool active;
  final double topPadding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        haptic: AppHaptic.selection,
        child: Padding(
          padding: EdgeInsets.only(top: topPadding),
          child: TweenAnimationBuilder<double>(
            // t: 0 = inactive, 1 = active. Driving one value lets the icon
            // cross-fade (outline to solid), lift (scale), and warm to teal
            // as one coordinated motion instead of an instant flip.
            tween: Tween(end: active ? 1.0 : 0.0),
            duration: AppDuration.base,
            curve: AppCurve.emphasized,
            builder: (context, t, _) {
              final color = Color.lerp(AppColors.secondary, AppColors.teal, t)!;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: Transform.scale(
                      scale: 1 + 0.10 * t,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Opacity(
                            opacity: 1 - t,
                            child: HeroIcon(icon, size: 24, color: color),
                          ),
                          Opacity(
                            opacity: t,
                            child: HeroIcon(
                              icon,
                              style: HeroIconStyle.solid,
                              size: 24,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    style: AppText.footnote.copyWith(
                      color: color,
                      letterSpacing: -0.4,
                      fontWeight: FontWeight.lerp(
                        FontWeight.w400,
                        FontWeight.w600,
                        t,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
