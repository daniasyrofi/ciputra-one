import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../screens/root_shell.dart';
import '../theme.dart';
import 'access_sheet.dart';

/// The unit card: teal hero with house render, access button and bill strip.
class HeroUnitCard extends StatelessWidget {
  const HeroUnitCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.heroSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/hero_bg.png', fit: BoxFit.cover),
                  Positioned(
                    right: 0,
                    bottom: -5,
                    child: ShaderMask(
                      shaderCallback: (rect) => const RadialGradient(
                        center: Alignment(0.7, 0.85),
                        radius: 1.15,
                        colors: [Colors.white, Colors.white, Colors.transparent],
                        stops: [0, 0.45, 1],
                      ).createShader(rect),
                      blendMode: BlendMode.dstIn,
                      child: Image.asset(
                        'assets/images/hero_house.png',
                        height: 161,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Image.asset(
                              'assets/images/logo_citra_sentul.png',
                              height: 20,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.teal,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'UNIT OWNER',
                                    style: AppText.caption2Em.copyWith(
                                      fontSize: 8,
                                      height: 1,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const HeroIcon(HeroIcons.shieldCheck,
                                      size: 10, color: Colors.white),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Citra Garden\nPuri London',
                              style:
                                  AppText.title2.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Cluster Alma • AD/23',
                              style:
                                  AppText.footnote.copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                        child: SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: FilledButton.icon(
                            onPressed: () => showAccessSheet(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.ink,
                              shape: const StadiumBorder(),
                            ),
                            icon: const HeroIcon(HeroIcons.qrCode,
                                style: HeroIconStyle.solid,
                                size: 20,
                                color: Colors.white),
                            label: Text(
                              'Tap to Access',
                              style: AppText.caption1Em
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: state.billPaid
                ? const SizedBox(width: double.infinity)
                : _BillStrip(
                    onTap: () => RootShell.of(context).goToTab(2),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BillStrip extends StatelessWidget {
  const _BillStrip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const HeroIcon(HeroIcons.calendarDays,
                    style: HeroIconStyle.solid,
                    size: 16,
                    color: AppColors.teal),
                const SizedBox(width: 4),
                Text(
                  '1 bill is waiting for payment',
                  style: AppText.caption1Em.copyWith(color: AppColors.teal),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  'View Bill',
                  style: AppText.caption2Em.copyWith(color: AppColors.teal),
                ),
                const HeroIcon(HeroIcons.chevronRight,
                    style: HeroIconStyle.solid,
                    size: 12,
                    color: AppColors.teal),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
