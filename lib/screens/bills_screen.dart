import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets/hero_unit_card.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key, required this.bottomPadding});

  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final unit = units[state.activeUnit];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding + 24),
        children: [
          Text('Bills', style: AppText.title2.copyWith(
              fontWeight: FontWeight.w600, color: AppColors.cardInk)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('IPL Maintenance — July', style: AppText.headline),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: state.billPaid
                            ? const Color(0xFFDDF3E4)
                            : const Color(0xFFFDE8E8),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        state.billPaid ? 'PAID' : 'DUE 10 JUL',
                        style: AppText.caption2Em.copyWith(
                          color: state.billPaid
                              ? const Color(0xFF1B7A45)
                              : const Color(0xFFC53A3A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${unit.shortTitle} • ${unit.subtitle}',
                  style: AppText.footnote.copyWith(color: AppColors.gray),
                ),
                const SizedBox(height: 16),
                Text('IDR 1,200,000',
                    style: AppText.title3Em.copyWith(fontSize: 24)),
                const SizedBox(height: 16),
                if (!state.billPaid)
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton(
                      onPressed: () => _confirmPayment(context, state),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        shape: const StadiumBorder(),
                      ),
                      child: Text('Pay Now',
                          style:
                              AppText.footnoteEm.copyWith(color: Colors.white)),
                    ),
                  )
                else
                  Row(
                    children: [
                      const HeroIcon(HeroIcons.checkCircle,
                          style: HeroIconStyle.solid,
                          size: 18,
                          color: Color(0xFF1B7A45)),
                      const SizedBox(width: 6),
                      Text(
                        'Paid just now via prototype wallet',
                        style: AppText.footnote
                            .copyWith(color: const Color(0xFF1B7A45)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Water — June', style: AppText.headline),
                    const SizedBox(height: 2),
                    Text('IDR 342,000',
                        style:
                            AppText.footnote.copyWith(color: AppColors.gray)),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF3E4),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'PAID',
                    style: AppText.caption2Em
                        .copyWith(color: const Color(0xFF1B7A45)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmPayment(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Confirm Payment',
                  style: AppText.title3Em, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                'Pay IPL Maintenance July for IDR 1,200,000?',
                style: AppText.footnote.copyWith(color: AppColors.gray),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 44,
                child: FilledButton(
                  onPressed: () {
                    state.payBill();
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Bill paid — thank you!'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    shape: const StadiumBorder(),
                  ),
                  child: Text('Pay IDR 1,200,000',
                      style: AppText.footnoteEm.copyWith(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
