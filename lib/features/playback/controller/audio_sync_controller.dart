import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/player_osd_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

/// Independent audio synchronisation using mpv's native `audio-delay`.
///
/// The playback speed and the video timestamps are never modified.
class AudioSyncController extends GetxController {
  static AudioSyncController get to => Get.find();

  static const double step = 0.05;
  static const double maxDelay = 10.0;

  final storage = RpLocalStorage();

  /// Audio delay in seconds. Positive values delay the audio, i.e. make it
  /// "slower" relative to the video.
  final RxDouble audioDelay = 0.0.obs;

  Timer? _persistTimer;

  Player get player => VideoPlayer.getInstance.player;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  @override
  void onClose() {
    _persistTimer?.cancel();
    super.onClose();
  }

  Future<void> _load() async {
    try {
      final saved = storage.readData<num>(RpKeysConstants.audioDelayKey);
      if (saved != null) {
        audioDelay.value = _clamp(saved.toDouble());
      }
    } catch (_) {
      audioDelay.value = 0;
    }
    await apply();
  }

  double _clamp(double value) {
    if (value.isNaN || value.isInfinite) return 0;
    return value.clamp(-maxDelay, maxDelay).toDouble();
  }

  /// Applies the current value to mpv. Called on startup and after a media
  /// file is opened so the user's preference survives track changes.
  Future<void> apply() async {
    final platform = player.platform;
    if (platform is NativePlayer) {
      try {
        await platform.setProperty(
          'audio-delay',
          audioDelay.value.toStringAsFixed(3),
        );
      } catch (_) {
        // Engine not ready; re-applied when media is loaded.
      }
    }
  }

  /// Shifts the audio delay by [delta] seconds.
  Future<void> adjust(double delta, {String? label}) async {
    audioDelay.value = _clamp(audioDelay.value + delta);
    await apply();
    _schedulePersist();
    PlayerOsdController.to.show(
      label ?? 'Audio delay $formatted',
      icon: Icons.av_timer,
    );
  }

  Future<void> reset() async {
    audioDelay.value = 0;
    await apply();
    await _persistNow();
    PlayerOsdController.to.show('Audio delay reset', icon: Icons.restart_alt);
  }

  Future<void> setDelay(double seconds) async {
    audioDelay.value = _clamp(seconds);
    await apply();
    _schedulePersist();
  }

  String get formatted {
    final sign = audioDelay.value > 0 ? '+' : '';
    return '$sign${audioDelay.value.toStringAsFixed(2)} s';
  }

  void _schedulePersist() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 400), _persistNow);
  }

  Future<void> _persistNow() async {
    try {
      await storage.saveData(
        RpKeysConstants.audioDelayKey,
        audioDelay.value,
      );
    } catch (_) {
      // Ignore storage failures during playback.
    }
  }
}
