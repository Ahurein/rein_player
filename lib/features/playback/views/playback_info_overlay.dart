import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/audio_sync_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_info_controller.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/duration_helper.dart';

/// Playback / media information overlay toggled with Tab.
class PlaybackInfoOverlay extends StatelessWidget {
  const PlaybackInfoOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!PlaybackInfoController.to.isVisible.value) {
        return const SizedBox.shrink();
      }

      final video = VideoAndControlController.to.currentVideo.value;
      if (video == null) return const SizedBox.shrink();

      final player = VideoAndControlController.to.videoPlayerController.player;
      final state = player.state;
      final tracks = state.tracks;

      final videoTrack = tracks.video.isNotEmpty ? tracks.video.first : null;
      final audioTrack = tracks.audio.isNotEmpty ? tracks.audio.first : null;

      final position = ControlsController.to.videoPosition.value;
      final duration = ControlsController.to.videoDuration.value;

      final rows = <MapEntry<String, String>>[
        MapEntry('File', video.name),
        MapEntry(
          'Resolution',
          state.width != null && state.height != null
              ? '${state.width} x ${state.height}'
              : 'N/A',
        ),
        if (videoTrack?.codec != null)
          MapEntry('Video codec', videoTrack!.codec!),
        if (videoTrack?.fps != null)
          MapEntry('Frame rate', '${videoTrack!.fps!.toStringAsFixed(3)} fps'),
        if (audioTrack?.codec != null)
          MapEntry('Audio codec', audioTrack!.codec!),
        if (audioTrack?.samplerate != null)
          MapEntry('Sample rate', '${audioTrack!.samplerate} Hz'),
        MapEntry('Playback speed', '${state.rate}x'),
        MapEntry('Subtitle delay', SubtitleController.to.delayFormatted),
        MapEntry('Audio delay', AudioSyncController.to.formatted),
        MapEntry('Volume', '${(state.volume).toStringAsFixed(0)}%'),
        if (position != null)
          MapEntry('Position', RpDurationHelper.formatDuration(position)),
        if (duration != null)
          MapEntry('Duration', RpDurationHelper.formatDuration(duration)),
      ];

      return Positioned(
        top: 16,
        right: 16,
        child: IgnorePointer(
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RpColors.black.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: RpColors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: RpColors.accent,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Playback Information',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                            color: RpColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 104,
                          child: Text(
                            row.key,
                            style: const TextStyle(
                              color: RpColors.white_300,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            row.value,
                            style: const TextStyle(
                              color: RpColors.white,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
