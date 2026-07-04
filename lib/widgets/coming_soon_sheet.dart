import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../theme.dart';

/// Per-feature copy for the coming-soon sheet. Unlisted features fall back
/// to a generic message, so any not-yet-built entry point can call
/// [showComingSoonSheet] without needing an entry here.
class _Feature {
  const _Feature({
    required this.icon,
    required this.badge,
    required this.description,
    this.points = const [],
  });

  final HeroIcons icon;
  final HeroIcons badge;
  final String description;
  final List<(HeroIcons, String)> points;
}

const _catalog = <String, _Feature>{
  'Guest Card': _Feature(
    icon: HeroIcons.identification,
    badge: HeroIcons.qrCode,
    description: 'Issue a digital gate pass so your visitors can enter smoothly.',
    points: [
      (HeroIcons.qrCode, 'Generate a one-time gate QR for each guest'),
      (HeroIcons.clock, 'Set how long the pass stays valid'),
      (HeroIcons.truck, 'Add a vehicle plate for faster entry'),
    ],
  ),
  'Help': _Feature(
    icon: HeroIcons.lifebuoy,
    badge: HeroIcons.chatBubbleLeftRight,
    description: 'Reach estate management and support whenever you need it.',
    points: [
      (HeroIcons.chatBubbleLeftRight, 'Chat with the management office'),
      (HeroIcons.bookOpen, 'Browse FAQs and resident guides'),
      (HeroIcons.phone, 'Call security in one tap'),
    ],
  ),
  'Settings': _Feature(
    icon: HeroIcons.cog6Tooth,
    badge: HeroIcons.sparkles,
    description: 'Personalize notifications, language, and account preferences.',
    points: [
      (HeroIcons.bell, 'Choose which alerts you receive'),
      (HeroIcons.language, 'Switch the app language'),
      (HeroIcons.userCircle, 'Manage your resident profile'),
    ],
  ),
  'Messages': _Feature(
    icon: HeroIcons.chatBubbleBottomCenterText,
    badge: HeroIcons.bell,
    description: 'Chat directly with management, security, and community.',
    points: [
      (HeroIcons.buildingOffice2, 'Message the management office'),
      (HeroIcons.shieldCheck, 'Reach security instantly'),
      (HeroIcons.userGroup, 'Join community announcements'),
    ],
  ),
  'Explore': _Feature(
    icon: HeroIcons.map,
    badge: HeroIcons.sparkles,
    description: 'Discover clusters, show units, and places around your estate.',
    points: [
      (HeroIcons.homeModern, 'Tour show units and clusters'),
      (HeroIcons.mapPin, 'Find nearby facilities and spots'),
      (HeroIcons.photo, 'Browse galleries and virtual tours'),
    ],
  ),
};

const _fallback = _Feature(
  icon: HeroIcons.sparkles,
  badge: HeroIcons.clock,
  description: "We're still building this — it'll be here soon.",
);

/// Universal "feature coming soon" bottom sheet. Pass the feature or item
/// name; recognized features show tailored highlights, everything else
/// shows a clean generic message.
Future<void> showComingSoonSheet(BuildContext context, String feature) {
  final info = _catalog[feature] ?? _fallback;

  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    backgroundColor: Colors.white,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IconBadge(icon: info.icon, badge: info.badge),
            const SizedBox(height: 16),
            Row(
              children: [
                Flexible(child: Text(feature, style: AppText.title2Em)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.heroSurface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('Coming soon',
                      style: AppText.caption2Em.copyWith(color: AppColors.teal)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(info.description,
                style: AppText.subhead.copyWith(color: AppColors.gray)),
            if (info.points.isNotEmpty) ...[
              const SizedBox(height: 20),
              for (final (icon, text) in info.points)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeroIcon(icon, size: 20, color: AppColors.teal),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(text,
                            style: AppText.subhead.copyWith(color: AppColors.ink)),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () => Navigator.pop(sheetContext),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text('Got it',
                    style: AppText.headline.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.badge});

  final HeroIcons icon;
  final HeroIcons badge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.teal,
              borderRadius: BorderRadius.circular(18),
            ),
            child: HeroIcon(icon,
                style: HeroIconStyle.solid, size: 32, color: Colors.white),
          ),
          Positioned(
            right: -4,
            top: -6,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: HeroIcon(badge,
                  style: HeroIconStyle.solid, size: 16, color: AppColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
