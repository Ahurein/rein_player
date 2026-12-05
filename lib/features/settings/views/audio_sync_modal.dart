import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/audio_sync_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';

/// Audio synchronisation controls backed by mpv's native `audio-delay`.
class AudioSyncModal extends StatelessWidget {
  const AudioSyncModal({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AudioSyncController.to;

    return Dialog(
      backgroundColor: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 440,
        height: 340,
        constraints: const BoxConstraints(minWidth: 300, minHeight: 280),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Obx(() {
          final delay = controller.audioDelay.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Audio Synchronization',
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
                'Positive values delay the audio (slower); negative values play '
                'it earlier (faster).',
                style: TextStyle(color: RpColors.white_300, fontSize: 12),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  controller.formatted,
                  style: const TextStyle(
                    color: RpColors.accent,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Slider(
                value: delay.clamp(
                  -AudioSyncController.maxDelay,
                  AudioSyncController.maxDelay,
                ),
                min: -AudioSyncController.maxDelay,
                max: AudioSyncController.maxDelay,
                divisions: 400,
                activeColor: RpColors.accent,
                onChanged: (value) => controller.setDelay(value),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () =>
                        controller.setDelay(delay - AudioSyncController.step),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: RpColors.white,
                    ),
                    child: const Text('-0.05 s', style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () =>
                        controller.setDelay(delay + AudioSyncController.step),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: RpColors.white,
                    ),
                    child: const Text('+0.05 s', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      await controller.reset();
                      RpSnackbar.success(
                        title: 'Audio synchronization',
                        message: 'Audio delay reset',
                      );
                    },
                    icon: const Icon(Icons.restore, size: 16),
                    label: const Text(
                      'Reset Delay',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: RpColors.black_600,
                      foregroundColor: RpColors.white,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text(
                      'Close',
                      style: TextStyle(color: RpColors.accent, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
