import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';

import '../motion.dart';
import '../theme.dart';

/// Numbered step indicator used in the AppBar of multi-step flows.
class FlowStepBar extends StatelessWidget {
  const FlowStepBar({super.key, required this.step, required this.labels});

  final int step;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0)
            AnimatedContainer(
              duration: AppDuration.base,
              curve: AppCurve.enter,
              width: 18,
              height: 1.5,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              color: i <= step ? AppColors.teal : AppColors.line,
            ),
          AnimatedContainer(
            duration: AppDuration.base,
            curve: AppCurve.enter,
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: i <= step ? AppColors.teal : AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: i <= step ? AppColors.teal : AppColors.line,
              ),
            ),
            child: Text('${i + 1}',
                style: AppText.caption2Em.copyWith(
                  color: i <= step ? Colors.white : AppColors.gray,
                )),
          ),
          const SizedBox(width: 6),
          Text(labels[i],
              style: (i == step ? AppText.footnoteEm : AppText.footnote)
                  .copyWith(color: i <= step ? AppColors.ink : AppColors.gray)),
        ],
      ],
    );
  }
}

/// White, top-bordered, safe-area-padded action bar pinned to the bottom.
class FlowBottomBar extends StatelessWidget {
  const FlowBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: child,
        ),
      ),
    );
  }
}

/// Elastic success check badge for flow completion screens.
class FlowSuccessCheck extends StatefulWidget {
  const FlowSuccessCheck({super.key});

  @override
  State<FlowSuccessCheck> createState() => _FlowSuccessCheckState();
}

class _FlowSuccessCheckState extends State<FlowSuccessCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  )..forward();

  @override
  void initState() {
    super.initState();
    // The completion moment earns a real haptic; it lands with the check.
    triggerHaptic(AppHaptic.success);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: CurvedAnimation(parent: _c, curve: Curves.elasticOut),
      child: Container(
        width: 88,
        height: 88,
        decoration: const BoxDecoration(
          color: AppColors.greenSoft,
          shape: BoxShape.circle,
        ),
        child: const HeroIcon(HeroIcons.check, size: 44, color: AppColors.green),
      ),
    );
  }
}

/// Standard white AppBar for flow screens, with a chevron-left back button.
AppBar flowAppBar(BuildContext context, {Widget? title, VoidCallback? onBack}) {
  return AppBar(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 0,
    leading: IconButton(
      icon: const HeroIcon(HeroIcons.chevronLeft, size: 22),
      onPressed: onBack ?? () => Navigator.pop(context),
    ),
    title: title,
    centerTitle: true,
  );
}
