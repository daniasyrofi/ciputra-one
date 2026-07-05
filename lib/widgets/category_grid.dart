import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../motion.dart';
import '../theme.dart';
import 'hero_morph.dart';
import 'reveal_image.dart';
import 'staggered_reveal.dart';

/// Shared identity for the [Hero] flight between a facility's grid card
/// and its detail header, derived from the same title used elsewhere as
/// the item's key (e.g. bookmarks). Kept as a top-level function so both
/// ends of the flight (this grid and the detail screen) derive the exact
/// same tag from the exact same input, without duplicating a string format.
String facilityHeroTag(String facility) => 'facility-hero-$facility';

/// One card in the category feed. Airbnb-style: swipeable square gallery,
/// title + a single decision-critical line, and at most one badge (only
/// when it truly matters: scarcity, status, or value).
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

/// Real content per Ciputra township (researched Jul 2026).
const locationCategoryItems = <String, Map<String, List<CategoryItem>>>{
  'Citra Sentul Raya': {
    'Activity': [
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/morning-yoga-1.webp',
          'assets/images/content/citra_sentul/morning-yoga-2.webp',
        ],
        title: 'Morning Yoga at Eco Club',
        subtitle: 'Today 07:00 · Eco Club',
        badge: '12 slots left',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/kids-art-workshop-1.webp',
          'assets/images/content/citra_sentul/kids-art-workshop-2.webp',
        ],
        title: 'Kids Art Workshop',
        subtitle: 'Sat 10:00 · Amphitheater Park',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/evening-badminton-1.webp',
          'assets/images/content/citra_sentul/evening-badminton-2.webp',
        ],
        title: 'Evening Badminton Session',
        subtitle: 'Today 19:00 · Sport Center',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/sunday-fun-run-1.webp',
          'assets/images/content/citra_sentul/sunday-fun-run-2.webp',
        ],
        title: 'Sunday Fun Run 5K',
        subtitle: 'Sun 06:00 · River Park Boulevard',
      ),
    ],
    'Facilities': [
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/eco-club-pool-1.webp',
          'assets/images/content/citra_sentul/eco-club-pool-2.webp',
        ],
        title: 'Eco Club Swimming Pool',
        subtitle: '06:00–21:00 · Eco Club',
        badge: 'Available now',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/gym-fitness-center-1.webp',
          'assets/images/content/citra_sentul/gym-fitness-center-2.webp',
        ],
        title: 'Gym & Fitness Center',
        subtitle: '05:30–22:00 · Eco Club',
        badge: 'Busy now',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/amphitheater-sport-center-1.webp',
          'assets/images/content/citra_sentul/amphitheater-sport-center-2.webp',
        ],
        title: 'Amphitheater & Sport Center',
        subtitle: 'By reservation · Slot 14:00',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/jogging-track-parks-1.webp',
          'assets/images/content/citra_sentul/jogging-track-parks-2.webp',
        ],
        title: 'Jogging Track & Parks',
        subtitle: 'Open 24 hours · River Park',
      ),
    ],
    'Events': [
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/weekend-community-market-1.webp',
          'assets/images/content/citra_sentul/weekend-community-market-2.webp',
        ],
        title: 'Weekend Community Market',
        subtitle: 'Sat 09 Aug · Amphitheater Park',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/sunset-cinema-1.webp',
          'assets/images/content/citra_sentul/sunset-cinema-2.webp',
        ],
        title: 'Sunset Cinema on the Lawn',
        subtitle: 'Fri 15 Aug 19:00 · Eco Club Lawn',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/independence-day-1.webp',
          'assets/images/content/citra_sentul/independence-day-2.webp',
        ],
        title: 'Independence Day Celebration',
        subtitle: 'Sun 17 Aug 07:00 · Amphitheater',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/sentul-trail-walk-1.webp',
          'assets/images/content/citra_sentul/sentul-trail-walk-2.webp',
        ],
        title: 'Sentul Trail Walk',
        subtitle: 'Sat 23 Aug 06:30 · Gunung Pancar',
      ),
    ],
    'Nearby': [
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/aeon-mall-1.webp',
          'assets/images/content/citra_sentul/aeon-mall-2.webp',
        ],
        title: 'AEON Mall Sentul City',
        subtitle: '7 min · Open until 22:00',
      ),
      CategoryItem(
        images: ['assets/images/content/citra_sentul/rs-emc-sentul.webp'],
        title: 'RS EMC Sentul',
        subtitle: '7 min · Open 24 hours',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/sentul-circuit-1.webp',
          'assets/images/content/citra_sentul/sentul-circuit-2.webp',
        ],
        title: 'Sirkuit Internasional Sentul',
        subtitle: '3 min · Event days only',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/jungleland-1.webp',
          'assets/images/content/citra_sentul/jungleland-2.webp',
        ],
        title: 'Jungleland Adventure Park',
        subtitle: '15 min · Open until 17:00',
      ),
    ],
    'Offers': [
      CategoryItem(
        images: ['assets/images/content/citra_sentul/weekend-brunch.webp'],
        title: '20% Off Weekend Brunch',
        subtitle: 'Eco Club Café · until 31 Aug',
        badge: '20% OFF',
        featured: true,
      ),
      CategoryItem(
        images: ['assets/images/content/citra_sentul/free-parking.webp'],
        title: 'Free Parking for 2 Hours',
        subtitle: 'AEON Mall Sentul · today only',
        badge: 'Today only',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/jungleland-b1g1-1.webp',
          'assets/images/content/citra_sentul/jungleland-b1g1-2.webp',
        ],
        title: 'Buy 1 Get 1 Ticket',
        subtitle: 'Jungleland · until Sunday',
        badge: 'B1G1',
      ),
      CategoryItem(
        images: [
          'assets/images/content/citra_sentul/free-gym-trial-1.webp',
          'assets/images/content/citra_sentul/free-gym-trial-2.webp',
        ],
        title: 'Free Gym Trial Class',
        subtitle: 'Eco Club Fitness · this week',
        badge: 'FREE',
      ),
    ],
  },
  'CitraGrand Cibubur CBD': {
    'Activity': [
      CategoryItem(
        images: [
          'assets/images/cbd_clubhouse.jpg',
          'assets/images/property_3.png',
        ],
        title: 'Morning Gym Class',
        subtitle: 'Today 07:00 · CBD Clubhouse',
        badge: '8 slots left',
      ),
      CategoryItem(
        images: [
          'assets/images/property_1.png',
          'assets/images/property_2.png',
        ],
        title: 'Community Bike Ride',
        subtitle: 'Sun 06:00 · Bike Lane Loop',
      ),
      CategoryItem(
        images: [
          'assets/images/property_2.png',
          'assets/images/property_1.png',
        ],
        title: 'Kids Basketball Clinic',
        subtitle: 'Sat 09:00 · Basketball Court',
      ),
      CategoryItem(
        images: [
          'assets/images/property_3.png',
          'assets/images/banner_smart_living.png',
        ],
        title: 'Morning Jogging Club',
        subtitle: 'Daily 05:30 · Jogging Track',
      ),
    ],
    'Facilities': [
      CategoryItem(
        images: [
          'assets/images/cbd_clubhouse.jpg',
          'assets/images/banner_discover.png',
        ],
        title: 'CitraGrand Clubhouse',
        subtitle: '06:00–21:00 · Pool & Gym',
        badge: 'Available now',
      ),
      CategoryItem(
        images: [
          'assets/images/property_1.png',
          'assets/images/banner_discover.png',
        ],
        title: 'Jogging Track & Bike Lane',
        subtitle: 'Open 24 hours · Main Loop',
      ),
      CategoryItem(
        images: ['assets/images/property_2.png'],
        title: 'Basketball Court',
        subtitle: 'Near Clubhouse',
        badge: 'Coming soon',
      ),
      CategoryItem(
        images: [
          'assets/images/property_3.png',
          'assets/images/property_1.png',
        ],
        title: 'Masjid CitraGrand',
        subtitle: 'Open for prayers · Central Park',
      ),
    ],
    'Events': [
      CategoryItem(
        images: [
          'assets/images/property_1.png',
          'assets/images/banner_discover.png',
        ],
        title: 'Weekend Farmers Market',
        subtitle: 'Sat 08:00 · Clubhouse Park',
      ),
      CategoryItem(
        images: [
          'assets/images/property_2.png',
          'assets/images/property_1.png',
        ],
        title: 'Fun Bike Cibubur',
        subtitle: 'Sun 06:30 · CBD Boulevard',
      ),
      CategoryItem(
        images: [
          'assets/images/banner_discover.png',
          'assets/images/property_3.png',
        ],
        title: 'Night Food Bazaar',
        subtitle: 'Fri 18:00 · CBD Commercial Row',
      ),
      CategoryItem(
        images: [
          'assets/images/property_3.png',
          'assets/images/banner_smart_living.png',
        ],
        title: 'Independence Day Ceremony',
        subtitle: 'Sun 17 Aug 07:00 · Central Park',
      ),
    ],
    'Nearby': [
      CategoryItem(
        images: [
          'assets/images/property_2.png',
          'assets/images/banner_smart_living.png',
        ],
        title: 'Trans Studio Mall Cibubur',
        subtitle: '12 min · Open until 22:00',
      ),
      CategoryItem(
        images: ['assets/images/property_1.png'],
        title: 'LRT Harjamukti Station',
        subtitle: '10 min · First train 05:30',
      ),
      CategoryItem(
        images: [
          'assets/images/property_3.png',
          'assets/images/property_1.png',
        ],
        title: 'RS Permata Cibubur',
        subtitle: '15 min · Open 24 hours',
      ),
      CategoryItem(
        images: [
          'assets/images/banner_discover.png',
          'assets/images/property_2.png',
        ],
        title: 'Taman Wiladatika',
        subtitle: '14 min · Open until 18:00',
      ),
    ],
    'Offers': [
      CategoryItem(
        images: [
          'assets/images/banner_smart_living.png',
          'assets/images/banner_discover.png',
        ],
        title: '15% Off Weekend Brunch',
        subtitle: 'Clubhouse Café · until 31 Aug',
        badge: '15% OFF',
        featured: true,
      ),
      CategoryItem(
        images: ['assets/images/property_1.png'],
        title: 'Free Shuttle to LRT',
        subtitle: 'CBD → Harjamukti · weekdays',
        badge: 'FREE',
      ),
      CategoryItem(
        images: [
          'assets/images/banner_discover.png',
          'assets/images/banner_smart_living.png',
        ],
        title: '20% Off Family Rides',
        subtitle: 'Trans Studio Cibubur · until Sunday',
        badge: '20% OFF',
      ),
      CategoryItem(
        images: [
          'assets/images/banner_smart_living.png',
          'assets/images/property_3.png',
        ],
        title: 'Buy 1 Get 1 Coffee',
        subtitle: 'CBD Walk tenant · this week',
        badge: 'B1G1',
      ),
    ],
  },
  'CitraLand Surabaya': {
    'Activity': [
      CategoryItem(
        images: ['assets/images/sby_golf.jpg', 'assets/images/property_1.png'],
        title: 'Sunrise Golf Session',
        subtitle: 'Today 06:00 · Ciputra Golf',
        badge: '4 tee times left',
      ),
      CategoryItem(
        images: [
          'assets/images/banner_discover.png',
          'assets/images/property_2.png',
        ],
        title: 'G-Walk Culinary Night',
        subtitle: 'Tonight 18:00 · G-Walk',
      ),
      CategoryItem(
        images: [
          'assets/images/property_2.png',
          'assets/images/property_1.png',
        ],
        title: 'Tennis Practice',
        subtitle: 'Sat 07:00 · Sports Club',
      ),
      CategoryItem(
        images: [
          'assets/images/sby_kidspool.jpg',
          'assets/images/property_3.png',
        ],
        title: 'Kids Water Playground',
        subtitle: 'Sun 08:00 · Family Pool',
      ),
    ],
    'Facilities': [
      CategoryItem(
        images: ['assets/images/sby_golf.jpg', 'assets/images/property_1.png'],
        title: 'Ciputra Golf, Club & Resto',
        subtitle: '06:00–18:00 · Bukit Golf',
        badge: 'Available now',
      ),
      CategoryItem(
        images: [
          'assets/images/banner_discover.png',
          'assets/images/property_2.png',
        ],
        title: 'G-Walk Promenade',
        subtitle: 'Open until 23:00 · CitraLand',
      ),
      CategoryItem(
        images: [
          'assets/images/property_3.png',
          'assets/images/property_1.png',
        ],
        title: 'Fresh Market CitraLand',
        subtitle: '05:00–13:00 · CitraLand',
      ),
      CategoryItem(
        images: [
          'assets/images/sby_sportclub.jpg',
          'assets/images/property_2.png',
        ],
        title: 'Sports Club',
        subtitle: '06:00–21:00 · Sports Club',
        badge: 'Busy now',
      ),
    ],
    'Events': [
      CategoryItem(
        images: [
          'assets/images/banner_discover.png',
          'assets/images/property_3.png',
        ],
        title: 'G-Walk Food Festival',
        subtitle: 'Sat 16:00 · G-Walk',
      ),
      CategoryItem(
        images: [
          'assets/images/property_2.png',
          'assets/images/property_1.png',
        ],
        title: 'UC Campus Expo',
        subtitle: 'Sat 09:00 · Universitas Ciputra',
      ),
      CategoryItem(
        images: [
          'assets/images/property_1.png',
          'assets/images/banner_smart_living.png',
        ],
        title: 'Golf Charity Tournament',
        subtitle: 'Sun 06:30 · Ciputra Golf',
      ),
      CategoryItem(
        images: [
          'assets/images/property_3.png',
          'assets/images/banner_discover.png',
        ],
        title: 'Car Free Day CitraLand',
        subtitle: 'Sun 06:00 · Boulevard',
      ),
    ],
    'Nearby': [
      CategoryItem(
        images: [
          'assets/images/property_2.png',
          'assets/images/banner_smart_living.png',
        ],
        title: 'Pakuwon Mall',
        subtitle: '11 min · Open until 22:00',
      ),
      CategoryItem(
        images: ['assets/images/property_1.png'],
        title: 'National Hospital',
        subtitle: '9 min · Open 24 hours',
      ),
      CategoryItem(
        images: [
          'assets/images/property_3.png',
          'assets/images/property_1.png',
        ],
        title: 'Universitas Ciputra',
        subtitle: '3 min · Campus hours',
      ),
      CategoryItem(
        images: [
          'assets/images/banner_discover.png',
          'assets/images/property_2.png',
        ],
        title: 'G-Walk',
        subtitle: '6 min · Open until 23:00',
      ),
    ],
    'Offers': [
      CategoryItem(
        images: [
          'assets/images/property_1.png',
          'assets/images/banner_smart_living.png',
        ],
        title: '20% Off Green Fee',
        subtitle: 'Ciputra Golf · weekdays',
        badge: '20% OFF',
        featured: true,
      ),
      CategoryItem(
        images: ['assets/images/banner_discover.png'],
        title: 'Buy 1 Get 1 Bubble Tea',
        subtitle: 'G-Walk tenant · until Sunday',
        badge: 'B1G1',
      ),
      CategoryItem(
        images: [
          'assets/images/property_2.png',
          'assets/images/banner_smart_living.png',
        ],
        title: 'Free Parking for 2 Hours',
        subtitle: 'Pakuwon Mall · min. spend',
        badge: 'Today only',
      ),
      CategoryItem(
        images: [
          'assets/images/property_3.png',
          'assets/images/banner_discover.png',
        ],
        title: 'Rp25K Market Voucher',
        subtitle: 'Fresh Market · this weekend',
        badge: 'Rp25K',
      ),
    ],
  },
};

/// Category feed: featured items as full-width banners, the rest in a
/// responsive grid (2 cols <600dp, 3 medium, 4 expanded; Material 3).
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.items,
    required this.loading,
    this.onItemTap,
    this.heroTagBuilder,
    this.animateIn = false,
  });

  final List<CategoryItem> items;
  final bool loading;

  /// When set, tapping a card invokes this instead of the default preview
  /// snackbar; e.g. Facilities routes to the booking flow.
  final void Function(CategoryItem item)? onItemTap;

  /// When set, each card's first image flies to a matching [HeroMorph] on
  /// the screen [onItemTap] navigates to. Leave null for categories with no
  /// shared-element destination (the image then renders as a plain, static
  /// thumbnail, current behavior).
  final Object Function(CategoryItem item)? heroTagBuilder;

  /// Stagger the card rows in when this grid appears: each row starts a
  /// beat after the previous one. Home enables this for feed switches
  /// (chip taps, unit changes) and leaves the very first render to the
  /// page-level entrance, which animates the whole feed as one block.
  final bool animateIn;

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
              ..._rows(
                List.generate(cols * 2, (_) => const _SkeletonCard()),
                cols,
                gap,
              ),
            ],
          );
        }

        final featured = items.where((i) => i.featured).toList();
        final rest = items.where((i) => !i.featured).toList();

        // Featured banner and each grid row are one block each, so the
        // staggered entrance reads top-to-bottom in reading order.
        final blocks = <Widget>[
          for (final item in featured)
            Padding(
              padding: const EdgeInsets.only(bottom: gap + 4),
              child: _FeaturedCard(
                item: item,
                onTap: onItemTap,
                heroTag: heroTagBuilder?.call(item),
              ),
            ),
          ..._rows(
            [
              for (final item in rest)
                _GalleryCard(
                  item: item,
                  onTap: onItemTap,
                  heroTag: heroTagBuilder?.call(item),
                ),
            ],
            cols,
            gap,
          ),
        ];

        if (!animateIn) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: blocks,
          );
        }

        // Tighter beats than the page entrance: rows are peers within one
        // region, not separate page sections.
        return EntranceChoreography(
          step: const Duration(milliseconds: 55),
          blockDuration: const Duration(milliseconds: 380),
          slideDistance: 12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: blocks,
        );
      },
    );
  }

  /// Rows of [cols] cells. Every row except the last carries its own
  /// bottom gap, so each row is a single self-contained block for the
  /// entrance choreography (a bare spacer between rows would otherwise
  /// eat a stagger beat of its own).
  List<Widget> _rows(List<Widget> cells, int cols, double gap) {
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += cols) {
      final row = cells.sublist(i, (i + cols).clamp(0, cells.length));
      rows.add(
        Padding(
          padding:
              EdgeInsets.only(bottom: i + cols < cells.length ? gap + 8 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var j = 0; j < cols; j++) ...[
                if (j > 0) SizedBox(width: gap),
                Expanded(child: j < row.length ? row[j] : const SizedBox()),
              ],
            ],
          ),
        ),
      );
    }
    return rows;
  }
}

/// Square, in-card swipeable photo gallery: browse photos without opening
/// the detail page, like Airbnb listing cards.
class _GalleryCard extends StatefulWidget {
  const _GalleryCard({required this.item, this.onTap, this.heroTag});

  final CategoryItem item;
  final void Function(CategoryItem item)? onTap;
  final Object? heroTag;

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
      onTap: () => widget.onTap != null
          ? widget.onTap!(item)
          : ScaffoldMessenger.of(context).showSnackBar(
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
                    itemBuilder: (_, i) {
                      final image = RevealImage(item.images[i]);
                      // Only the first page carries the Hero: it's the one
                      // that matches the destination header, and only one
                      // instance of a given Hero tag may exist in the tree.
                      if (i == 0 && widget.heroTag != null) {
                        return HeroMorph(
                          tag: widget.heroTag!,
                          radius: 16,
                          child: image,
                        );
                      }
                      return image;
                    },
                  ),
                  if (item.badge != null)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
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
                    child: PressableScale(
                      onTap: () => state.toggleSaved(item.title),
                      haptic: AppHaptic.selection,
                      pressedScale: 0.88,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: AnimatedContainer(
                          duration: AppDuration.quick,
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
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: i == _page ? 1 : 0.45,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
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
  const _FeaturedCard({required this.item, this.onTap, this.heroTag});

  final CategoryItem item;
  final void Function(CategoryItem item)? onTap;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final image = RevealImage(item.images.first);

    return PressableScale(
      onTap: () => onTap != null
          ? onTap!(item)
          : ScaffoldMessenger.of(context).showSnackBar(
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
              heroTag != null
                  ? HeroMorph(tag: heroTag!, radius: 16, child: image)
                  : image,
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
                      horizontal: 10,
                      vertical: 5,
                    ),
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
                      style: AppText.footnote.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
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
    return const _Pulse(child: _Bone(height: 150, radius: 16));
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
      opacity: Tween(
        begin: 1.0,
        end: 0.45,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}
