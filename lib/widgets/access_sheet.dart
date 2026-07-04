import 'dart:async';

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../theme.dart';
import 'fake_qr.dart';
import 'hero_unit_card.dart';

Future<void> showAccessSheet(BuildContext context, [UnitInfo? unit]) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => AccessSheet(unit: unit ?? units.first),
  );
}

/// Gate-access QR bottom sheet with a refresh countdown.
class AccessSheet extends StatefulWidget {
  const AccessSheet({super.key, required this.unit});

  final UnitInfo unit;

  @override
  State<AccessSheet> createState() => _AccessSheetState();
}

class _AccessSheetState extends State<AccessSheet> {
  static const _window = 59;
  int _seed = 7;
  int _secondsLeft = _window;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) {
          _seed++;
          _secondsLeft = _window;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _refresh() => setState(() {
        _seed++;
        _secondsLeft = _window;
      });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.heroTeal,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text('Access QR', style: AppText.title3Em.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text(
            '${widget.unit.title.replaceAll('\n', ' ')} • ${widget.unit.subtitle}',
            style: AppText.footnote.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey(_seed),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: FakeQr(seed: _seed, size: 200),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Refreshes in 0:${_secondsLeft.toString().padLeft(2, '0')}',
            style: AppText.footnoteEm.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Show this code at the boom gate scanner',
            style: AppText.caption1.copyWith(
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              onPressed: _refresh,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                shape: const StadiumBorder(),
              ),
              icon: const HeroIcon(HeroIcons.arrowPath,
                  size: 18, color: Colors.white),
              label: Text(
                'Refresh Code',
                style: AppText.caption1Em.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
