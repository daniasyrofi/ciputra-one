import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';
import 'reveal_image.dart';

class _Banner {
  const _Banner(this.image, this.color, this.title, this.caption);

  final String image;
  final Color color;
  final String title;
  final String caption;
}

const _banners = [
  _Banner(
    'assets/images/new_park_avenue_smart_living.webp',
    AppColors.teal,
    'Smart Living\nStarts Here',
    'Access your home and\nfacilities in one app.',
  ),
  _Banner(
    'assets/images/new_park_avenue_discover.webp',
    AppColors.navy,
    'Discover More\nAround You',
    'Nearby places and\nlatest promos.',
  ),
  _Banner(
    'assets/images/new_park_avenue_connected.webp',
    AppColors.deepTeal,
    'Connected to\nWhat Matters',
    'Your home and\nsurroundings.',
  ),
];

/// Auto-advancing promo banner carousel with page dots.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key});

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % _banners.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: PageView.builder(
              controller: _controller,
              itemCount: _banners.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => _BannerSlide(banner: _banners[i]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _banners.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 1.3),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: i == _page ? 1 : 0.3,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerSlide extends StatelessWidget {
  const _BannerSlide({required this.banner});

  final _Banner banner;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RevealImage(banner.image),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                banner.color,
                banner.color.withValues(alpha: 0.8),
                banner.color.withValues(alpha: 0),
              ],
              stops: const [0, 0.35, 0.75],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                banner.title,
                style: AppText.subheadEm.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                banner.caption,
                style: AppText.caption2.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
