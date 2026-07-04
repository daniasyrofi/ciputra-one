import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme.dart';

/// Dev-only floating QR (bottom-right, web only): scan to open the running
/// prototype on a phone. LAN_URL is injected via --dart-define; falls back
/// to the current address so it still works when opened via the LAN IP.
class DevQrOverlay extends StatefulWidget {
  const DevQrOverlay({super.key});

  static const _lanUrl = String.fromEnvironment('LAN_URL');

  @override
  State<DevQrOverlay> createState() => _DevQrOverlayState();
}

class _DevQrOverlayState extends State<DevQrOverlay> {
  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || !_visible) return const SizedBox.shrink();

    final url = DevQrOverlay._lanUrl.isNotEmpty
        ? DevQrOverlay._lanUrl
        : Uri.base.toString();

    return Positioned(
      right: 12,
      bottom: 12,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 140,
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Try on phone',
                    style: AppText.caption2Em.copyWith(color: AppColors.gray),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _visible = false),
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: HeroIcon(HeroIcons.xMark,
                          size: 14, color: AppColors.gray),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              QrImageView(
                data: url,
                version: QrVersions.auto,
                size: 116,
                padding: EdgeInsets.zero,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.ink,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
