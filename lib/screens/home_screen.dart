import 'dart:async';

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../motion.dart';
import '../theme.dart';
import '../widgets/category_grid.dart';
import '../widgets/coming_soon_sheet.dart';
import '../widgets/hero_unit_card.dart';
import '../widgets/promo_carousel.dart';
import '../widgets/reveal_image.dart';
import '../widgets/staggered_reveal.dart';
import 'booking_flow.dart';
import 'report_flow.dart';

const _chips = [
  (HeroIcons.sparkles, 'Activity'),
  (HeroIcons.buildingOffice2, 'Facilities'),
  (HeroIcons.presentationChartLine, 'Events'),
  (HeroIcons.map, 'Nearby'),
  (HeroIcons.tag, 'Offers'),
];

const _quickActions = [
  ('assets/images/icon_my_unit.png', 'My Unit'),
  ('assets/images/icon_basket.png', 'Guest Card'),
  ('assets/images/icon_basket.png', 'Report'),
  ('assets/images/icon_basket.png', 'Help'),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.bottomPadding});

  final double bottomPadding;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _chip = 0;
  bool _loading = false;

  // The very first feed render is animated by the page-level entrance
  // choreography as one block; after any switch (chip tap, unit change)
  // the grid staggers its own card rows in instead.
  bool _feedSwitched = false;
  Timer? _loadTimer;
  final _chipScroll = ScrollController();

  @override
  void dispose() {
    _loadTimer?.cancel();
    _chipScroll.dispose();
    super.dispose();
  }

  void _refreshForUnit() {
    setState(() {
      _chip = 0;
      _loading = true;
      _feedSwitched = true;
    });
    if (_chipScroll.hasClients) {
      _chipScroll.animateTo(
        0,
        duration: AppDuration.quick,
        curve: AppCurve.enter,
      );
    }
    _loadTimer?.cancel();
    _loadTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  void _selectChip(int i) {
    if (i == _chip) return;
    triggerHaptic(AppHaptic.selection);
    setState(() {
      _chip = i;
      _loading = true;
      _feedSwitched = true;
    });
    _loadTimer?.cancel();
    _loadTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Material 3 window size classes: compact <600dp keeps the 20px frame
    // gutter; medium/expanded (tablets) widen it.
    final gutter = MediaQuery.sizeOf(context).width >= 600 ? 32.0 : 20.0;
    final state = AppScope.of(context);
    final township = townships[state.activeTownship];
    final location = township.location;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: widget.bottomPadding + 24),
        children: [
          // Blocks cascade in on first open, each starting a beat after the
          // previous one, so the page builds top-to-bottom instead of
          // popping in as a single frame.
          EntranceChoreography(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 6),
                child: _HomeHeader(onLocationChanged: _refreshForUnit),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 6),
                child: UnitCardsPager(
                  // Keyed by location: switching township mounts a fresh pager
                  // (own units, own settle/strip timers) instead of continuing
                  // the previous township's PageView.
                  key: ValueKey(location),
                  township: township,
                  activeUnit: state.activeUnit,
                  onUnitChanged: (_) => _refreshForUnit(),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 6),
                child: Row(
                  children: [
                    for (final (i, action) in _quickActions.indexed) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _QuickAction(
                          image: action.$1,
                          label: action.$2,
                          onTap: () => _handleQuickAction(context, action.$2),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 6),
                child: const PromoCarousel(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SizedBox(
                  height: 34,
                  child: ListView.separated(
                    controller: _chipScroll,
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: gutter),
                    itemCount: _chips.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final active = i == _chip;
                      return PressableScale(
                        onTap: () => _selectChip(i),
                        haptic: AppHaptic.none,
                        child: AnimatedContainer(
                          duration: AppDuration.quick,
                          curve: AppCurve.enter,
                          padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
                          decoration: BoxDecoration(
                            color: active ? AppColors.teal : AppColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 2,
                                      offset: const Offset(0, 1),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            children: [
                              HeroIcon(
                                _chips[i].$1,
                                size: 16,
                                color: active
                                    ? Colors.white
                                    : AppColors.secondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _chips[i].$2,
                                style:
                                    (active
                                            ? AppText.footnoteEm
                                            : AppText.footnote)
                                        .copyWith(
                                          color: active
                                              ? Colors.white
                                              : AppColors.secondary,
                                        ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 10),
                child: AnimatedSwitcher(
                  duration: AppDuration.base,
                  switchInCurve: AppCurve.enter,
                  switchOutCurve: AppCurve.exit,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.03),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: CategoryGrid(
                    key: ValueKey('$location-${_chips[_chip].$2}-$_loading'),
                    items: locationCategoryItems[location]![_chips[_chip].$2]!,
                    loading: _loading,
                    // Facilities lead to booking; every other category item is
                    // not built out yet, so it shows the universal coming-soon sheet.
                    onItemTap: _chips[_chip].$2 == 'Facilities'
                        ? (item) => openBookingFlow(
                            context,
                            facility: item.title,
                            images: item.images,
                            subtitle: item.subtitle,
                          )
                        : (item) => showComingSoonSheet(context, item.title),
                    heroTagBuilder: _chips[_chip].$2 == 'Facilities'
                        ? (item) => facilityHeroTag(item.title)
                        : null,
                    animateIn: _feedSwitched,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onLocationChanged});

  final VoidCallback onLocationChanged;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final location = townships[state.activeTownship].location;

    return Row(
      children: [
        PressableScale(
          onTap: () => _showProfileSheet(context),
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFE3EAEA),
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: Transform.rotate(
              angle: 0.064,
              child: Image.asset(
                'assets/images/avatar_fox.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Expanded(
          child: PressableScale(
            onTap: () =>
                _showLocationSheet(context, onChanged: onLocationChanged),
            pressedScale: 0.98,
            child: Column(
              children: [
                Text(
                  'CURRENT LOCATION',
                  style: AppText.label.copyWith(color: AppColors.secondary),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const HeroIcon(
                      HeroIcons.mapPin,
                      size: 20,
                      color: AppColors.ink,
                    ),
                    const SizedBox(width: 4),
                    Text(location, style: AppText.headline),
                    const SizedBox(width: 4),
                    const HeroIcon(
                      HeroIcons.chevronDown,
                      style: HeroIconStyle.solid,
                      size: 16,
                      color: AppColors.ink,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        PressableScale(
          onTap: () => _showNotificationsSheet(context),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.teal,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: HeroIcon(
                        HeroIcons.bell,
                        style: HeroIconStyle.solid,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (state.unreadCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white),
                      ),
                      child: Text(
                        '${state.unreadCount}',
                        style: AppText.caption1Em.copyWith(
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.image,
    required this.label,
    required this.onTap,
  });

  final String image;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      haptic: AppHaptic.selection,
      child: Container(
        height: 84,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadow.card,
        ),
        child: Column(
          children: [
            Image.asset(image, width: 44, height: 44),
            const SizedBox(height: 4),
            Text(label, style: AppText.caption1Em),
          ],
        ),
      ),
    );
  }
}

void _showLocationSheet(
  BuildContext context, {
  required VoidCallback onChanged,
}) {
  final state = AppScope.of(context);
  final currentIndex = state.activeTownship;

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    backgroundColor: Colors.white,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Choose Location', style: AppText.title3Em),
            const SizedBox(height: 4),
            Text(
              'Each location holds your unit(s) there.',
              style: AppText.footnote.copyWith(color: AppColors.gray),
            ),
            const SizedBox(height: 8),
            for (final (i, township) in townships.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () {
                  final changed = i != currentIndex;
                  if (changed) triggerHaptic(AppHaptic.selection);
                  state.setActiveTownship(i);
                  Navigator.pop(sheetContext);
                  if (changed) onChanged();
                },
                leading: const HeroIcon(
                  HeroIcons.mapPin,
                  size: 22,
                  color: AppColors.teal,
                ),
                title: Text(township.location, style: AppText.body),
                subtitle: Text(
                  township.units.length > 1
                      ? '${township.units.length} units'
                      : township.units.first.shortTitle,
                  style: AppText.footnote.copyWith(color: AppColors.gray),
                ),
                trailing: i == currentIndex
                    ? const HeroIcon(
                        HeroIcons.checkCircle,
                        style: HeroIconStyle.solid,
                        color: AppColors.teal,
                      )
                    : null,
              ),
          ],
        ),
      ),
    ),
  );
}

void _showNotificationsSheet(BuildContext context) {
  final state = AppScope.of(context);
  state.readNotifications();

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    backgroundColor: Colors.white,
    builder: (sheetContext) => _NotificationsSheet(
      billPaid: state.billPaid,
      onAction: (message) {
        Navigator.pop(sheetContext);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.teal,
            ),
          );
      },
    ),
  );
}

class _NotificationsSheet extends StatefulWidget {
  const _NotificationsSheet({required this.billPaid, required this.onAction});

  final bool billPaid;
  final ValueChanged<String> onAction;

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  bool _allRead = false;

  @override
  Widget build(BuildContext context) {
    final today = [
      (
        widget.billPaid ? HeroIcons.checkCircle : HeroIcons.documentText,
        widget.billPaid ? 'Payment received' : 'IPL bill is due soon',
        widget.billPaid
            ? 'IPL Maintenance July is settled. Thank you!'
            : 'Pay before 10 Jul to avoid late fees.',
        widget.billPaid ? null : 'View bill',
      ),
      (
        HeroIcons.archiveBox,
        'Your package has arrived',
        'A package for AD/23 is waiting at the Main Gate security desk.',
        'Pickup details',
      ),
      (
        HeroIcons.wrenchScrewdriver,
        'Technician visit confirmed',
        'Air conditioner inspection is scheduled today at 14:00–16:00.',
        null,
      ),
    ];
    const earlier = [
      (
        HeroIcons.shieldCheck,
        'Guest access completed',
        'Rani checked out through the Main Gate at 18:42.',
        null,
      ),
      (
        HeroIcons.megaphone,
        'Water maintenance notice',
        'Water service will pause on Saturday from 09:00–11:00.',
        null,
      ),
    ];

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        child: CustomScrollView(
          shrinkWrap: true,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              sliver: SliverToBoxAdapter(
                child: _NotificationSheetHeader(
                  allRead: _allRead,
                  onMarkAllRead: () => setState(() => _allRead = true),
                ),
              ),
            ),
            _NotificationGroup(
              label: 'Today',
              notifications: today,
              allRead: _allRead,
              onAction: widget.onAction,
            ),
            _NotificationGroup(
              label: 'Earlier',
              notifications: earlier,
              allRead: true,
              onAction: widget.onAction,
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
          ],
        ),
      ),
    );
  }
}

class _NotificationSheetHeader extends StatelessWidget {
  const _NotificationSheetHeader({
    required this.allRead,
    required this.onMarkAllRead,
  });

  final bool allRead;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text('Notifications', style: AppText.title1)),
        TextButton(
          onPressed: allRead ? null : onMarkAllRead,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.teal,
            disabledForegroundColor: AppColors.gray,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
          child: Text(
            allRead ? 'All read' : 'Mark all read',
            style: AppText.footnoteEm.copyWith(
              color: allRead ? AppColors.gray : AppColors.teal,
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationGroup extends StatelessWidget {
  const _NotificationGroup({
    required this.label,
    required this.notifications,
    required this.allRead,
    required this.onAction,
  });

  final String label;
  final List<(HeroIcons, String, String, String?)> notifications;
  final bool allRead;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverList.separated(
        itemCount: notifications.length + 1,
        separatorBuilder: (_, index) => SizedBox(height: index == 0 ? 10 : 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(
              label,
              style: AppText.subheadEm.copyWith(color: AppColors.cardInk),
            );
          }

          final item = notifications[index - 1];
          return _LightNotificationCard(
            icon: item.$1,
            title: item.$2,
            message: item.$3,
            actionLabel: item.$4,
            unread: !allRead && index > 1,
            onAction: () => onAction(item.$2),
          );
        },
      ),
    );
  }
}

class _LightNotificationCard extends StatelessWidget {
  const _LightNotificationCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.unread,
    required this.onAction,
    this.actionLabel,
  });

  final HeroIcons icon;
  final String title;
  final String message;
  final String? actionLabel;
  final bool unread;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unread ? const Color(0xFFEAF4F3) : const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: unread ? Border.all(color: const Color(0xFFC8DEDB)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFE3E3E3),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: HeroIcon(icon, size: 21, color: AppColors.secondary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppText.subheadEm.copyWith(
                          color: AppColors.cardInk,
                        ),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.only(top: 6, left: 8),
                        decoration: const BoxDecoration(
                          color: AppColors.cardInk,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: AppText.footnote.copyWith(color: AppColors.gray),
                ),
                if (actionLabel != null) ...[
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: AppColors.teal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      minimumSize: const Size(0, 40),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      actionLabel!,
                      style: AppText.caption1Em.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _handleQuickAction(BuildContext context, String label) {
  switch (label) {
    case 'Report':
      openReportFlow(context);
    case 'My Unit':
      _showMyUnitSheet(context);
    default:
      showComingSoonSheet(context, label);
  }
}

/// My Unit gives quick access to the resident's bookings and reports,
/// the two flows' "my list" views live behind it.
void _showMyUnitSheet(BuildContext context) {
  final state = AppScope.of(context);
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    backgroundColor: Colors.white,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Unit', style: AppText.title3Em),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const HeroIcon(
                HeroIcons.calendarDays,
                size: 22,
                color: AppColors.teal,
              ),
              title: Text('My Bookings', style: AppText.body),
              trailing: Text(
                '${state.bookings.length}',
                style: AppText.footnoteEm.copyWith(color: AppColors.gray),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
                );
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const HeroIcon(
                HeroIcons.clipboardDocumentList,
                size: 22,
                color: AppColors.teal,
              ),
              title: Text('My Reports', style: AppText.body),
              trailing: Text(
                '${state.reports.length}',
                style: AppText.footnoteEm.copyWith(color: AppColors.gray),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyReportsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

void _showProfileSheet(BuildContext context) {
  final state = AppScope.of(context);
  final unit = activeUnitOf(state);
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    backgroundColor: Colors.white,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFE3EAEA),
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/avatar_fox.png',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
            Text('Dani Asyrofi', style: AppText.title3Em),
            const SizedBox(height: 4),
            Text(
              '${_titleCase(unit.badge)} • ${unit.shortTitle}',
              style: AppText.footnote.copyWith(color: AppColors.gray),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const HeroIcon(
                HeroIcons.bookmark,
                size: 22,
                color: AppColors.teal,
              ),
              title: Text('Saved items', style: AppText.body),
              trailing: Text(
                '${state.saved.length}',
                style: AppText.footnoteEm.copyWith(color: AppColors.gray),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _showSavedSheet(context);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const HeroIcon(
                HeroIcons.cog6Tooth,
                size: 22,
                color: AppColors.teal,
              ),
              title: Text('Settings', style: AppText.body),
              onTap: () {
                Navigator.pop(sheetContext);
                showComingSoonSheet(context, 'Settings');
              },
            ),
          ],
        ),
      ),
    ),
  );
}

String _titleCase(String s) => s
    .split(' ')
    .map((w) => w.isEmpty ? w : '${w[0]}${w.substring(1).toLowerCase()}')
    .join(' ');

void _showSavedSheet(BuildContext context) {
  final state = AppScope.of(context);

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    backgroundColor: Colors.white,
    builder: (_) => ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final savedItems = [
          for (final cats in locationCategoryItems.values)
            for (final list in cats.values)
              for (final item in list)
                if (state.saved.contains(item.title)) item,
        ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saved items', style: AppText.title3Em),
                const SizedBox(height: 8),
                if (savedItems.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Nothing saved yet. Tap the bookmark on any card.',
                        style: AppText.footnote.copyWith(color: AppColors.gray),
                      ),
                    ),
                  )
                else
                  for (final item in savedItems)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: RevealImage(item.images.first),
                        ),
                      ),
                      title: Text(
                        item.title,
                        style: AppText.footnoteEm,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        item.subtitle,
                        style: AppText.footnote.copyWith(color: AppColors.gray),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: GestureDetector(
                        onTap: () => state.toggleSaved(item.title),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: HeroIcon(
                            HeroIcons.bookmark,
                            style: HeroIconStyle.solid,
                            size: 20,
                            color: AppColors.teal,
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
