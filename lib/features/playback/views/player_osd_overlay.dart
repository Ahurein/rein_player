import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/player_osd_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';

/// Transient notification shown on top of the video while the user changes
/// brightness, delay, speed, etc.
class PlayerOsdOverlay extends StatelessWidget {
  const PlayerOsdOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final controller = PlayerOsdController.to;
      if (!controller.isVisible.value) {
        return const SizedBox.shrink();
      }

      return Positioned(
        top: 20,
        left: 0,
        right: 0,
        child: IgnorePointer(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: RpColors.black.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: RpColors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    controller.icon.value,
                    color: RpColors.accent,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    controller.message.value,
                    style: const TextStyle(
                      color: RpColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
