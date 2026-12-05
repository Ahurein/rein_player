import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/player_osd_controller.dart';
import 'package:rein_player/features/settings/models/video_adjustments.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

/// Applies the real-time colour adjustments to the mpv engine.
///
/// The values are sent to libmpv through media_kit's [NativePlayer.setProperty]
/// so the decoded video itself is processed - no UI overlays are involved.
class VideoAdjustmentsController extends GetxController {
  static VideoAdjustmentsController get to => Get.find();

  final storage = RpLocalStorage();

  final Rx<VideoAdjustments> adjustments =
      const VideoAdjustments().obs;

  Player get player => VideoPlayer.getInstance.player;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = storage.readData(RpKeysConstants.videoAdjustmentsKey);
      adjustments.value = VideoAdjustments.fromJson(data);
    } catch (_) {
      adjustments.value = const VideoAdjustments();
    }
    await applyAll();
  }

  Future<void> _setProperty(String property, double value) async {
    final platform = player.platform;
    if (platform is NativePlayer) {
      try {
        await platform.setProperty(property, value.toStringAsFixed(2));
      } catch (_) {
        // The engine may not be ready yet; values are re-applied on load.
      }
    }
  }

  /// Pushes every stored adjustment to mpv. Called on startup and after a new
  /// media file is opened, because mpv resets some output state on load.
  Future<void> applyAll() async {
    final values = adjustments.value;
    await _setProperty('brightness', values.brightness);
    await _setProperty('contrast', values.contrast);
    await _setProperty('saturation', values.saturation);
    await _setProperty('hue', values.hue);
  }

  Future<void> _persist() async {
    try {
      await storage.saveData(
        RpKeysConstants.videoAdjustmentsKey,
        adjustments.value.toJson(),
      );
    } catch (_) {
      // Persistence failures must never interrupt playback.
    }
  }

  Future<void> _update(
    VideoAdjustments next, {
    required String property,
    required double value,
    String? osdLabel,
  }) async {
    adjustments.value = next;
    await _setProperty(property, value);
    await _persist();
    if (osdLabel != null) {
      PlayerOsdController.to.show(osdLabel, icon: Icons.tune);
    }
  }

  Future<void> adjustBrightness(double delta) async {
    final value = VideoAdjustments.clampValue(
      adjustments.value.brightness + delta,
    );
    await _update(
      adjustments.value.copyWith(brightness: value),
      property: 'brightness',
      value: value,
      osdLabel: 'Brightness ${_format(value)}',
    );
  }

  Future<void> adjustContrast(double delta) async {
    final value = VideoAdjustments.clampValue(
      adjustments.value.contrast + delta,
    );
    await _update(
      adjustments.value.copyWith(contrast: value),
      property: 'contrast',
      value: value,
      osdLabel: 'Contrast ${_format(value)}',
    );
  }

  Future<void> adjustSaturation(double delta) async {
    final value = VideoAdjustments.clampValue(
      adjustments.value.saturation + delta,
    );
    await _update(
      adjustments.value.copyWith(saturation: value),
      property: 'saturation',
      value: value,
      osdLabel: 'Saturation ${_format(value)}',
    );
  }

  Future<void> adjustHue(double delta) async {
    final value = VideoAdjustments.clampValue(
      adjustments.value.hue + delta,
    );
    await _update(
      adjustments.value.copyWith(hue: value),
      property: 'hue',
      value: value,
      osdLabel: 'Hue ${_format(value)}',
    );
  }

  Future<void> setBrightness(double value) async {
    final clamped = VideoAdjustments.clampValue(value);
    await _update(
      adjustments.value.copyWith(brightness: clamped),
      property: 'brightness',
      value: clamped,
    );
  }

  Future<void> setContrast(double value) async {
    final clamped = VideoAdjustments.clampValue(value);
    await _update(
      adjustments.value.copyWith(contrast: clamped),
      property: 'contrast',
      value: clamped,
    );
  }

  Future<void> setSaturation(double value) async {
    final clamped = VideoAdjustments.clampValue(value);
    await _update(
      adjustments.value.copyWith(saturation: clamped),
      property: 'saturation',
      value: clamped,
    );
  }

  Future<void> setHue(double value) async {
    final clamped = VideoAdjustments.clampValue(value);
    await _update(
      adjustments.value.copyWith(hue: clamped),
      property: 'hue',
      value: clamped,
    );
  }

  /// Resets all four channels back to the original video colours.
  Future<void> resetAll({bool notify = true}) async {
    adjustments.value = const VideoAdjustments();
    await applyAll();
    await _persist();
    if (notify) {
      PlayerOsdController.to.show('Image adjustments reset', icon: Icons.restart_alt);
    }
  }

  String _format(double value) {
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(0)}%';
  }
}
