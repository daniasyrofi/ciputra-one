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
    const raise = 18.0;
    return SizedBox(
      height: navHeight + raise,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: raise,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            top: raise + 8,
            child: Row(
              children: [
                _NavItem(
                  icon: HeroIcons.homeModern,
                  label: 'Home',
                  active: current == 0,
                  onTap: () => onSelect(0),
                ),
                _NavItem(
                  icon: HeroIcons.globeAlt,
                  label: 'Explore',
                  active: current == 1,
                  onTap: () => onSelect(1),
                ),
                const Expanded(child: SizedBox()),
                _NavItem(
                  icon: HeroIcons.documentText,
                  label: 'Bills',
                  active: current == 2,
                  onTap: () => onSelect(2),
                ),
                _NavItem(
                  icon: HeroIcons.chatBubbleBottomCenterText,
                  label: 'Inbox',
                  active: current == 3,
                  onTap: () => onSelect(3),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: PressableScale(
              onTap: onAccess,
              haptic: AppHaptic.medium,
              pressedScale: 0.93,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      shape: BoxShape.circle,
                      boxShadow: [
                        // Branded navy glow: a colored lift reads richer than
                        // a neutral drop shadow for a primary action.
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.38),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.20),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: HeroIcon(
                        HeroIcons.qrCode,
                        style: HeroIconStyle.solid,
                        size: 26,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Access',
                    style: AppText.subheadEm.copyWith(color: AppColors.navy),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final HeroIcons icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        haptic: AppHaptic.selection,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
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
