import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/screenshot_controller.dart';
import 'package:rein_player/features/settings/controller/video_adjustments_controller.dart';
import 'package:rein_player/features/settings/models/video_adjustments.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';

/// Sliders for the mpv video equalizer channels (brightness, contrast,
/// saturation, hue) plus screenshot options.
class VideoAdjustmentsModal extends StatelessWidget {
  const VideoAdjustmentsModal({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = VideoAdjustmentsController.to;

    return Dialog(
      backgroundColor: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.55,
        height: MediaQuery.of(context).size.height * 0.72,
        constraints: const BoxConstraints(
          maxWidth: 520,
          maxHeight: 720,
          minWidth: 320,
          minHeight: 400,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Video Adjustments',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: RpColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: RpColors.white),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Applied directly by the mpv engine in real time.',
              style: TextStyle(color: RpColors.white_300, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Obx(() {
                  final values = controller.adjustments.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _AdjustmentSlider(
                        label: 'Brightness',
                        value: values.brightness,
                        onChanged: controller.setBrightness,
                        onDecrease: () => controller.adjustBrightness(-1),
                        onIncrease: () => controller.adjustBrightness(1),
                      ),
                      _AdjustmentSlider(
                        label: 'Contrast',
                        value: values.contrast,
                        onChanged: controller.setContrast,
                        onDecrease: () => controller.adjustContrast(-1),
                        onIncrease: () => controller.adjustContrast(1),
                      ),
                      _AdjustmentSlider(
                        label: 'Saturation',
                        value: values.saturation,
                        onChanged: controller.setSaturation,
                        onDecrease: () => controller.adjustSaturation(-1),
                        onIncrease: () => controller.adjustSaturation(1),
                      ),
                      _AdjustmentSlider(
                        label: 'Hue',
                        value: values.hue,
                        onChanged: controller.setHue,
                        onDecrease: () => controller.adjustHue(-1),
                        onIncrease: () => controller.adjustHue(1),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              await controller.resetAll();
                              RpSnackbar.success(
                                title: 'Video adjustments',
                                message: 'Reset to original colours',
                              );
                            },
                            icon: const Icon(Icons.restore, size: 16),
                            label: const Text(
                              'Reset All',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: RpColors.black_600,
                              foregroundColor: RpColors.white,
                            ),
                          ),
                        ],
                      ),
                      const Divider(
                        height: 32,
                        color: RpColors.black_600,
                      ),
                      Text(
                        'Screenshots',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: RpColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Obx(() {
                        final screenshot = ScreenshotController.to;
                        final directory = screenshot.outputDirectory.value;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              directory.isEmpty
                                  ? 'Default folder: Pictures/ReinPlayer'
                                  : directory,
                              style: const TextStyle(
                                color: RpColors.white_300,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: screenshot.pickOutputDirectory,
                                  icon: const Icon(Icons.folder_open, size: 16),
                                  label: const Text(
                                    'Change Folder',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: RpColors.white,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                OutlinedButton.icon(
                                  onPressed: screenshot.capture,
                                  icon: const Icon(Icons.camera_alt, size: 16),
                                  label: const Text(
                                    'Capture Now',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: RpColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdjustmentSlider extends StatelessWidget {
  const _AdjustmentSlider({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final display = value > 0
        ? '+${value.toStringAsFixed(0)}%'
        : '${value.toStringAsFixed(0)}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(color: RpColors.white, fontSize: 13),
            ),
            const Spacer(),
            IconButton(
              onPressed: onDecrease,
              icon: const Icon(Icons.remove, size: 16),
              color: RpColors.white_300,
              visualDensity: VisualDensity.compact,
            ),
            SizedBox(
              width: 56,
              child: Text(
                display,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: RpColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: onIncrease,
              icon: const Icon(Icons.add, size: 16),
              color: RpColors.white_300,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        Slider(
          value: value.clamp(VideoAdjustments.minValue, VideoAdjustments.maxValue),
          min: VideoAdjustments.minValue,
          max: VideoAdjustments.maxValue,
          divisions: 200,
          activeColor: RpColors.accent,
          onChanged: onChanged,
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}
