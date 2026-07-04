import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../theme.dart';

class Property {
  const Property({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.beds,
    required this.baths,
    required this.images,
  });

  final String id;
  final String name;
  final double rating;
  final int reviews;
  final String price;
  final int beds;
  final int baths;
  final List<String> images;
}

/// Listing card: swipeable photo carousel, bookmark toggle, details row.
class PropertyCard extends StatefulWidget {
  const PropertyCard({super.key, required this.property, required this.width});

  final Property property;
  final double width;

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = widget.property;
    final saved = state.saved.contains(p.id);

    return SizedBox(
      width: widget.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: widget.width * 0.75,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _controller,
                    itemCount: p.images.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => ColoredBox(
                      color: const Color(0xFFDCD9D9),
                      child: Image.asset(p.images[i], fit: BoxFit.cover),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: GestureDetector(
                      onTap: () => state.toggleSaved(p.id),
                      child: ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: saved
                                  ? Colors.white.withValues(alpha: 0.9)
                                  : Colors.black.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Center(
                              child: HeroIcon(
                                HeroIcons.bookmark,
                                style: saved
                                    ? HeroIconStyle.solid
                                    : HeroIconStyle.outline,
                                size: 20,
                                color: saved ? AppColors.teal : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(36),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 6),
                            color: const Color(0xFF111111).withValues(alpha: 0.3),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < p.images.length; i++)
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 2.9),
                                    width: 5.8,
                                    height: 5.8,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEFEFE).withValues(
                                          alpha: i == _page ? 1 : 0.3),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: AppText.title3Em),
                      Row(
                        children: [
                          const HeroIcon(HeroIcons.star,
                              style: HeroIconStyle.solid,
                              size: 16,
                              color: Colors.black),
                          const SizedBox(width: 2),
                          Text('${p.rating}', style: AppText.footnoteEm),
                          const SizedBox(width: 2),
                          Text(
                            '(${p.reviews} Reviews)',
                            style: AppText.footnote
                                .copyWith(color: AppColors.gray),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      p.price,
                      style: AppText.headline
                          .copyWith(color: AppColors.priceInk),
                    ),
                    Text(
                      '/month',
                      style: AppText.footnote.copyWith(color: AppColors.gray),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                const Icon(Icons.bed_outlined, size: 15, color: AppColors.gray),
                const SizedBox(width: 6),
                Text(
                  '${p.beds} Bedrooms',
                  style: AppText.footnote.copyWith(color: AppColors.gray),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.bathtub_outlined,
                    size: 13, color: AppColors.gray),
                const SizedBox(width: 6),
                Text(
                  '${p.baths} Bathrooms',
                  style: AppText.footnote.copyWith(color: AppColors.gray),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
