import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../theme.dart';
import 'reveal_image.dart';

/// One card in the category feed. Airbnb-style: swipeable square gallery,
/// title + a single decision-critical line, and at most one badge (only
/// when it truly matters — scarcity, status, or value).
class CategoryItem {
  const CategoryItem({
    required this.images,
    required this.title,
    required this.subtitle,
    this.badge,
    this.featured = false,
  });

  final List<String> images;
  final String title;
  final String subtitle;
  final String? badge;

  /// Featured items render as a full-width banner row to vary the feed rhythm.
  final bool featured;
}

const categoryItems = <String, List<CategoryItem>>{
  'Activity': [
    CategoryItem(
      images: [
        'assets/images/banner_smart_living.png',
        'assets/images/banner_discover.png',
      ],
      title: 'Morning Yoga at Eco Club',
      subtitle: 'Today 07:00 · Eco Club',
      badge: '12 slots left',
    ),
    CategoryItem(
      images: [
        'assets/images/property_3.png',
        'assets/images/banner_smart_living.png',
      ],
      title: 'Kids Art Workshop',
      subtitle: 'Sat 10:00 · Amphitheater Park',
    ),
    CategoryItem(
      images: [
        'assets/images/property_1.png',
        'assets/images/property_2.png',
      ],
      title: 'Evening Badminton Session',
      subtitle: 'Today 19:00 · Sport Center',
    ),
    CategoryItem(
      images: [
        'assets/images/property_2.png',
        'assets/images/property_1.png',
      ],
      title: 'Sunday Fun Run 5K',
      subtitle: 'Sun 06:00 · River Park Boulevard',
    ),
  ],
  'Facilities': [
    CategoryItem(
      images: [
        'assets/images/banner_discover.png',
        'assets/images/banner_smart_living.png',
      ],
      title: 'Eco Club Swimming Pool',
      subtitle: '06:00–21:00 · Eco Club',
      badge: 'Available now',
    ),
    CategoryItem(
      images: [
        'assets/images/banner_smart_living.png',
        'assets/images/property_3.png',
      ],
      title: 'Gym & Fitness Center',
      subtitle: '05:30–22:00 · Eco Club',
      badge: 'Busy now',
    ),
    CategoryItem(
      images: [
        'assets/images/property_2.png',
        'assets/images/property_1.png',
      ],
      title: 'Amphitheater & Sport Center',
      subtitle: 'By reservation · Slot 14:00',
    ),
    CategoryItem(
      images: [
        'assets/images/property_1.png',
        'assets/images/banner_discover.png',
      ],
      title: 'Jogging Track & Parks',
      subtitle: 'Open 24 hours · River Park',
    ),
  ],
  'Events': [
    CategoryItem(
      images: [
        'assets/images/property_1.png',
        'assets/images/banner_discover.png',
      ],
      title: 'Weekend Community Market',
      subtitle: 'Sat 09 Aug · Amphitheater Park',
    ),
    CategoryItem(
      images: [
        'assets/images/banner_discover.png',
        'assets/images/property_3.png',
      ],
      title: 'Sunset Cinema on the Lawn',
      subtitle: 'Fri 15 Aug 19:00 · Eco Club Lawn',
    ),
    CategoryItem(
      images: [
        'assets/images/property_3.png',
        'assets/images/property_1.png',
      ],
      title: 'Independence Day Celebration',
      subtitle: 'Sun 17 Aug 07:00 · Amphitheater',
    ),
    CategoryItem(
      images: [
        'assets/images/property_2.png',
        'assets/images/banner_smart_living.png',
      ],
      title: 'Sentul Trail Walk',
      subtitle: 'Sat 23 Aug 06:30 · Gunung Pancar',
    ),
  ],
  'Nearby': [
    CategoryItem(
      images: [
        'assets/images/property_2.png',
        'assets/images/banner_smart_living.png',
      ],
      title: 'AEON Mall Sentul City',
      subtitle: '7 min · Open until 22:00',
    ),
    CategoryItem(
      images: [
        'assets/images/property_1.png',
      ],
      title: 'RS EMC Sentul',
      subtitle: '7 min · Open 24 hours',
    ),
    CategoryItem(
      images: [
        'assets/images/property_3.png',
        'assets/images/property_1.png',
      ],
      title: 'Sirkuit Internasional Sentul',
      subtitle: '3 min · Event days only',
    ),
    CategoryItem(
      images: [
        'assets/images/banner_discover.png',
        'assets/images/property_2.png',
      ],
      title: 'Jungleland Adventure Park',
      subtitle: '15 min · Open until 17:00',
    ),
  ],
  'Offers': [
    CategoryItem(
      images: [
        'assets/images/banner_smart_living.png',
        'assets/images/banner_discover.png',
      ],
      title: '20% Off Weekend Brunch',
      subtitle: 'Eco Club Café · until 31 Aug',
      badge: '20% OFF',
      featured: true,
    ),
    CategoryItem(
      images: [
        'assets/images/property_2.png',
      ],
      title: 'Free Parking for 2 Hours',
      subtitle: 'AEON Mall Sentul · today only',
      badge: 'Today only',
    ),
    CategoryItem(
      images: [
        'assets/images/banner_discover.png',
        'assets/images/banner_smart_living.png',
      ],
      title: 'Buy 1 Get 1 Ticket',
      subtitle: 'Jungleland · until Sunday',
      badge: 'B1G1',
    ),
    CategoryItem(
      images: [
        'assets/images/banner_smart_living.png',
        'assets/images/property_3.png',
      ],
      title: 'Free Gym Trial Class',
      subtitle: 'Eco Club Fitness · this week',
      badge: 'FREE',
    ),
  ],
};

/// Category feed: featured items as full-width banners, the rest in a
/// responsive grid (2 cols <600dp, 3 medium, 4 expanded — Material 3).
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key, required this.items, required this.loading});

  final List<CategoryItem> items;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 840 ? 4 : (w >= 600 ? 3 : 2);
        const gap = 12.0;
        final hasFeatured = items.any((i) => i.featured);

        if (loading) {
          return Column(
            children: [
              if (hasFeatured) ...[
                const _SkeletonBanner(),
                const SizedBox(height: gap + 4),
              ],
              _chunkedRows(
                List.generate(cols * 2, (_) => const _SkeletonCard()),
                cols,
                gap,
              ),
            ],
          );
        }

        final featured = items.where((i) => i.featured).toList();
        final rest = items.where((i) => !i.featured).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in featured) ...[
              _FeaturedCard(item: item),
              const SizedBox(height: gap + 4),
            ],
            _chunkedRows(
              [for (final item in rest) _GalleryCard(item: item)],
              cols,
              gap,
            ),
          ],
        );
      },
    );
  }

  Widget _chunkedRows(List<Widget> cells, int cols, double gap) {
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += cols) {
      final row = cells.sublist(i, (i + cols).clamp(0, cells.length));
      rows.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var j = 0; j < cols; j++) ...[
            if (j > 0) SizedBox(width: gap),
            Expanded(
              child: j < row.length ? row[j] : const SizedBox(),
            ),
          ],
        ],
      ));
      if (i + cols < cells.length) rows.add(SizedBox(height: gap + 8));
    }
    return Column(children: rows);
  }
}

/// Square, in-card swipeable photo gallery — browse photos without opening
/// the detail page, like Airbnb listing cards.
class _GalleryCard extends StatefulWidget {
  const _GalleryCard({required this.item});

  final CategoryItem item;

  @override
  State<_GalleryCard> createState() => _GalleryCardState();
}

class _GalleryCardState extends State<_GalleryCard> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final state = AppScope.of(context);
    final saved = state.saved.contains(item.title);

    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.title} (prototype)'),
          behavior: SnackBarBehavior.floating,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _controller,
                    itemCount: item.images.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => RevealImage(item.images[i]),
                  ),
                  if (item.badge != null)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(item.badge!, style: AppText.caption1Em),
                      ),
                    ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => state.toggleSaved(item.title),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: saved
                                ? Colors.white
                                : Colors.black.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: HeroIcon(
                              HeroIcons.bookmark,
                              style: saved
                                  ? HeroIconStyle.solid
                                  : HeroIconStyle.outline,
                              size: 14,
                              color: saved ? AppColors.teal : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (item.images.length > 1)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 8,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < item.images.length; i++)
                            Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                    alpha: i == _page ? 1 : 0.45),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: AppText.subheadEm,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            item.subtitle,
            style: AppText.footnote.copyWith(color: AppColors.gray),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Full-width banner card slotted into the feed to break the grid rhythm.
class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.item});

  final CategoryItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.title} (prototype)'),
          behavior: SnackBarBehavior.floating,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 150,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RevealImage(item.images.first),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.deepTeal.withValues(alpha: 0.9),
                      AppColors.deepTeal.withValues(alpha: 0.55),
                      Colors.transparent,
                    ],
                    stops: const [0, 0.45, 0.85],
                  ),
                ),
              ),
              if (item.badge != null)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(item.badge!, style: AppText.caption1Em),
                  ),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppText.headline.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: AppText.footnote
                          .copyWith(color: Colors.white.withValues(alpha: 0.85)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonBanner extends StatelessWidget {
  const _SkeletonBanner();

  @override
  Widget build(BuildContext context) {
    return const _Pulse(
      child: _Bone(height: 150, radius: 16),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return _Pulse(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          AspectRatio(aspectRatio: 1, child: _Bone(radius: 16)),
          SizedBox(height: 10),
          _Bone(width: 130, height: 13),
          SizedBox(height: 8),
          _Bone(width: 90, height: 10),
        ],
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  const _Bone({this.width, this.height, this.radius = 6});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: RevealImage.bone,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Gentle opacity pulse for skeleton placeholders.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});

  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.45).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: widget.child,
    );
  }
}
