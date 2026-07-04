import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../theme.dart';
import 'reveal_image.dart';

/// One card in the Airbnb-style category grid. The same shape serves all
/// five categories; fields map per category (schedule = hours / distance /
/// validity, meta = availability / status / audience / benefit).
class CategoryItem {
  const CategoryItem({
    required this.image,
    required this.title,
    required this.category,
    required this.schedule,
    required this.location,
    required this.meta,
    required this.cta,
  });

  final String image;
  final String title;
  final String category;
  final String schedule;
  final String location;
  final String meta;
  final String cta;
}

const categoryItems = <String, List<CategoryItem>>{
  'Activity': [
    CategoryItem(
      image: 'assets/images/banner_smart_living.png',
      title: 'Morning Yoga at Clubhouse',
      category: 'Wellness Class',
      schedule: 'Today, 07:00–08:00',
      location: 'Sentul Clubhouse',
      meta: '12 slots left',
      cta: 'Book Now',
    ),
    CategoryItem(
      image: 'assets/images/property_3.png',
      title: 'Kids Art Session',
      category: 'Family Activity',
      schedule: 'Sat, 10:00–11:30',
      location: 'Community Hall',
      meta: 'Registration required',
      cta: 'Join Activity',
    ),
    CategoryItem(
      image: 'assets/images/property_1.png',
      title: 'Evening Badminton Session',
      category: 'Sports',
      schedule: 'Today, 19:00–20:00',
      location: 'Indoor Court',
      meta: 'Available today',
      cta: 'Reserve Slot',
    ),
  ],
  'Facilities': [
    CategoryItem(
      image: 'assets/images/banner_discover.png',
      title: 'Swimming Pool',
      category: 'Resident Facility',
      schedule: 'Open 06:00–21:00',
      location: 'Near Clubhouse',
      meta: 'Available now',
      cta: 'View Details',
    ),
    CategoryItem(
      image: 'assets/images/property_2.png',
      title: 'Function Hall',
      category: 'Event Space',
      schedule: 'Open by reservation',
      location: 'Capacity 80 people',
      meta: 'Next slot: 14:00',
      cta: 'Book Facility',
    ),
    CategoryItem(
      image: 'assets/images/banner_smart_living.png',
      title: 'Gym & Fitness Room',
      category: 'Wellness Facility',
      schedule: 'Open 05:30–22:00',
      location: 'Tower A, Level 2',
      meta: 'Busy right now',
      cta: 'See Availability',
    ),
  ],
  'Events': [
    CategoryItem(
      image: 'assets/images/property_1.png',
      title: 'Weekend Community Market',
      category: 'Open for all residents',
      schedule: 'Sat, 09 Aug · 08:00–14:00',
      location: 'Central Plaza',
      meta: 'Open for all residents',
      cta: 'View Event',
    ),
    CategoryItem(
      image: 'assets/images/banner_discover.png',
      title: 'Movie Night at the Lawn',
      category: 'Family Friendly',
      schedule: 'Fri, 15 Aug · 19:00',
      location: 'Green Park Area',
      meta: 'Family Friendly',
      cta: 'Register',
    ),
    CategoryItem(
      image: 'assets/images/property_3.png',
      title: 'Independence Day Celebration',
      category: 'Resident Event',
      schedule: 'Sun, 17 Aug · 07:00',
      location: 'Main Community Area',
      meta: 'Resident Event',
      cta: 'See Schedule',
    ),
  ],
  'Nearby': [
    CategoryItem(
      image: 'assets/images/property_2.png',
      title: 'Ciputra Mall Sentul',
      category: 'Shopping & Dining',
      schedule: '8 min away',
      location: 'Open until 22:00',
      meta: 'Open now',
      cta: 'Explore Place',
    ),
    CategoryItem(
      image: 'assets/images/property_1.png',
      title: 'Sentul Medical Center',
      category: 'Healthcare',
      schedule: '6 min away',
      location: 'Open 24 hours',
      meta: 'Open now',
      cta: 'View Details',
    ),
    CategoryItem(
      image: 'assets/images/banner_smart_living.png',
      title: 'Daily Mart',
      category: 'Convenience Store',
      schedule: '3 min away',
      location: 'Open until 23:00',
      meta: 'Open now',
      cta: 'Get Directions',
    ),
  ],
  'Offers': [
    CategoryItem(
      image: 'assets/images/banner_smart_living.png',
      title: '20% Off Weekend Brunch',
      category: 'The Garden Café',
      schedule: 'For Ciputra residents',
      location: 'Valid until 31 Aug',
      meta: '20% OFF',
      cta: 'Claim Offer',
    ),
    CategoryItem(
      image: 'assets/images/property_2.png',
      title: 'Free Parking for 2 Hours',
      category: 'Ciputra Mall Sentul',
      schedule: 'Minimum spend applies',
      location: 'Valid today only',
      meta: 'FREE',
      cta: 'View Promo',
    ),
    CategoryItem(
      image: 'assets/images/banner_discover.png',
      title: 'Buy 1 Get 1 Coffee',
      category: 'Kopi Corner',
      schedule: 'Exclusive app offer',
      location: 'Valid until Sunday',
      meta: 'B1G1',
      cta: 'Use Now',
    ),
  ],
};

/// Airbnb-style responsive grid: 2 columns on phones (compact <600dp),
/// 3 on tablets (medium), 4 on expanded — per Material 3 breakpoints.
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
        final cardW = (w - (cols - 1) * gap) / cols;
        final imageH = cardW * 0.95;
        final extent = imageH + 158;
        final count = loading ? cols * 2 : items.length;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: gap,
            mainAxisSpacing: 24,
            mainAxisExtent: extent,
          ),
          itemCount: count,
          itemBuilder: (context, i) => loading
              ? _SkeletonCard(imageHeight: imageH)
              : _ItemCard(item: items[i % items.length]),
        );
      },
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item});

  final CategoryItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.cta}: ${item.title} (prototype)'),
          behavior: SnackBarBehavior.floating,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: RevealImage(item.image),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: HeroIcon(HeroIcons.bookmark,
                          size: 15, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: AppText.subheadEm,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            item.category,
            style: AppText.caption1.copyWith(color: AppColors.gray),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${item.schedule} · ${item.location}',
            style: AppText.footnote.copyWith(color: AppColors.gray),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            item.meta,
            style: AppText.caption1Em.copyWith(color: AppColors.teal),
            maxLines: 1,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              item.cta,
              style: AppText.footnoteEm.copyWith(color: AppColors.teal),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pulsing skeleton card shown while the category "data" loads.
class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard({required this.imageHeight});

  final double imageHeight;

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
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
    const bone = Color(0xFFE8ECEB);

    Widget bar(double width, double height, [double radius = 6]) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: bone,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.45).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: bar(double.infinity, widget.imageHeight, 14)),
          const SizedBox(height: 10),
          bar(140, 14),
          const SizedBox(height: 8),
          bar(90, 10),
          const SizedBox(height: 10),
          bar(170, 10),
          const SizedBox(height: 12),
          bar(96, 26, 999),
        ],
      ),
    );
  }
}
