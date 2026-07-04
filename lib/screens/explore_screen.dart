import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/coming_soon_sheet.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, required this.bottomPadding});

  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    const spots = [
      ('assets/images/banner_discover.png', 'Eco Club'),
      ('assets/images/property_1.png', 'Cluster Rhine'),
      ('assets/images/banner_smart_living.png', 'New Park Avenue Show Unit'),
      ('assets/images/property_2.png', 'Tiber Highland'),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding + 24),
        children: [
          Text('Explore',
              style: AppText.title2.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.cardInk)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.9,
            children: [
              for (final (image, name) in spots)
                GestureDetector(
                  onTap: () => showComingSoonSheet(context, name),
                  child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(image, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.55),
                            ],
                            stops: const [0.5, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 10,
                        child: Text(
                          name,
                          style: AppText.subheadEm
                              .copyWith(color: Colors.white),
                        ),
                      ),
                    ],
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
