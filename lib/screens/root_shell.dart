import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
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

class RootShellState extends State<RootShell> {
  int _tab = 0;

  void goToTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final navHeight = 72.0 + (bottomInset > 0 ? bottomInset : 16.0);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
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
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomNav(
              current: _tab,
              navHeight: navHeight,
              onSelect: goToTab,
              onAccess: () => showAccessSheet(
                context,
                units[AppScope.of(context).activeUnit],
              ),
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
            child: GestureDetector(
              onTap: onAccess,
              behavior: HitTestBehavior.opaque,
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
                        BoxShadow(
                          color: AppColors.navy.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: HeroIcon(HeroIcons.qrCode,
                          style: HeroIconStyle.solid,
                          size: 26,
                          color: Colors.white),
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
    final color = active ? AppColors.teal : AppColors.secondary;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HeroIcon(
              icon,
              style: active ? HeroIconStyle.solid : HeroIconStyle.outline,
              size: 24,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: (active ? AppText.footnoteEm : AppText.footnote)
                  .copyWith(color: color, letterSpacing: -0.4),
            ),
          ],
        ),
      ),
    );
  }
}
