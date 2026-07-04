import 'package:flutter/material.dart';

import '../theme.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key, required this.bottomPadding});

  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    const messages = [
      ('Management Office', 'Your access card request has been approved.', '2h'),
      ('Security', 'Guest "Rani" checked in at the North Gate.', '5h'),
      ('Ciputra Club', 'Weekend yoga class is back — book your spot.', '1d'),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding + 24),
        children: [
          Text('Inbox',
              style: AppText.title2.copyWith(
                  fontWeight: FontWeight.w600, color: AppColors.cardInk)),
          const SizedBox(height: 8),
          for (final (sender, preview, time) in messages)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.heroSurface,
                child: Text(
                  sender[0],
                  style: AppText.headline.copyWith(color: AppColors.teal),
                ),
              ),
              title: Text(sender, style: AppText.footnoteEm),
              subtitle: Text(
                preview,
                style: AppText.footnote.copyWith(color: AppColors.gray),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Text(
                time,
                style: AppText.caption1.copyWith(color: AppColors.gray),
              ),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Opening chat with $sender (prototype)'),
                  behavior: SnackBarBehavior.floating,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
