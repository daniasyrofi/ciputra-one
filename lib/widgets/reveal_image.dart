import 'package:flutter/material.dart';

/// Asset image that reveals with a fade over a skeleton-bone backdrop,
/// so cards never flash blank while the image decodes.
class RevealImage extends StatelessWidget {
  const RevealImage(this.asset, {super.key, this.fit = BoxFit.cover});

  final String asset;
  final BoxFit fit;

  static const bone = Color(0xFFE8ECEB);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: bone,
      child: Image.asset(
        asset,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            child: child,
          );
        },
      ),
    );
  }
}
