import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/player_osd_controller.dart';

/// PotPlayer-style frame stretching.
///
/// PotPlayer uses Num 6 / Num 4 to widen or narrow the frame horizontally,
/// Num 8 / Num 2 to change its height and Num 5 to restore the actual size.
/// ReinPlayer applies the same idea on the mpv engine by overriding the
/// displayed video aspect ratio, so the decoded picture itself is stretched
/// horizontally or vertically instead of being covered by a UI overlay.
class VideoStretchController extends GetxController {
  static VideoStretchController get to => Get.find();

  /// One numpad press changes the frame by 5%, like a small PotPlayer step.
  static const double step = 0.05;
  static const double minScale = 0.5;
  static const double maxScale = 2.0;

  final RxDouble horizontalScale = 1.0.obs;
  final RxDouble verticalScale = 1.0.obs;

  StreamSubscription<VideoParams>? _videoParamsSub;
  double? _lastAppliedRatio;

  Player get player => VideoPlayer.getInstance.player;

  @override
  void onInit() {
    super.onInit();
    try {
      // mpv resets the aspect override when a new file is loaded and the new
      // video's dimensions are only known after it has been probed, so the
      // stretch is re-applied whenever the video parameters change.
      _videoParamsSub = player.stream.videoParams.listen((_) {
        if (isStretched) _applyOverride();
      });
    } catch (_) {
      // The engine may not be ready yet.
    }
  }

  @override
  void onClose() {
    _videoParamsSub?.cancel();
    super.onClose();
  }

  bool get isStretched =>
      (horizontalScale.value - 1).abs() > 0.0001 ||
      (verticalScale.value - 1).abs() > 0.0001;

  static double clampScale(double value) =>
      value.clamp(minScale, maxScale).toDouble();

  /// Display aspect ratio for a [width] x [height] video after applying the
  /// horizontal and vertical stretch factors, honouring mpv's rotation.
  static double stretchedAspect({
    required int width,
    required int height,
    required double horizontalScale,
    required double verticalScale,
    int rotation = 0,
  }) {
    if (width <= 0 || height <= 0) return 0;
    final rotated = rotation % 180 != 0;
    final w = (rotated ? height : width).toDouble();
    final h = (rotated ? width : height).toDouble();
    return (w * horizontalScale) / (h * verticalScale);
  }

  Future<void> stretchHorizontalUp() => _adjust(horizontal: step);

  Future<void> stretchHorizontalDown() => _adjust(horizontal: -step);

  Future<void> stretchVerticalUp() => _adjust(vertical: step);

  Future<void> stretchVerticalDown() => _adjust(vertical: -step);

  Future<void> _adjust({double horizontal = 0, double vertical = 0}) async {
    horizontalScale.value = clampScale(horizontalScale.value + horizontal);
    verticalScale.value = clampScale(verticalScale.value + vertical);

    await _applyOverride();
    PlayerOsdController.to.show(
      'Stretch H ${_percent(horizontalScale.value)} · '
      'V ${_percent(verticalScale.value)}',
      icon: Icons.aspect_ratio,
    );
  }

  /// Re-applies the current stretch after a new media file has been opened, so
  /// the override uses the new video's natural aspect ratio.
  Future<void> apply() async {
    if (!isStretched) return;
    await _applyOverride();
  }

  /// Restores the actual size (PotPlayer Num 5).
  Future<void> reset({bool notify = true}) async {
    horizontalScale.value = 1.0;
    verticalScale.value = 1.0;
    _lastAppliedRatio = null;
    await _setAspectOverride(null);
    if (notify) {
      PlayerOsdController.to.show(
        'Stretch reset',
        icon: Icons.restart_alt,
      );
    }
  }

  Future<void> _applyOverride() async {
    final aspect = await _naturalAspect();
    if (aspect == null || aspect <= 0) return;

    // The scales may have changed while the video size was being read, so the
    // ratio is computed from the latest values.
    final ratio = aspect * horizontalScale.value / verticalScale.value;
    if (_lastAppliedRatio != null &&
        (ratio - _lastAppliedRatio!).abs() < 0.000001) {
      return;
    }
    _lastAppliedRatio = ratio;
    await _setAspectOverride(ratio);
  }

  /// The video's own display aspect ratio, independent of any override.
  Future<double?> _naturalAspect() async {
    final platform = player.platform;
    int? width = player.state.videoParams.w ?? player.state.width;
    int? height = player.state.videoParams.h ?? player.state.height;

    if ((width == null || height == null) && platform is NativePlayer) {
      try {
        width ??= int.tryParse(await platform.getProperty('video-params/w'));
        height ??= int.tryParse(await platform.getProperty('video-params/h'));
      } catch (_) {
        // The engine may not have a video loaded yet.
      }
    }
    if (width == null || height == null) return null;

    final aspect = stretchedAspect(
      width: width,
      height: height,
      horizontalScale: 1,
      verticalScale: 1,
      rotation: player.state.videoParams.rotate ?? 0,
    );
    return aspect > 0 ? aspect : null;
  }

  Future<void> _setAspectOverride(double? ratio) async {
    final platform = player.platform;
    if (platform is! NativePlayer) return;
    try {
      await platform.setProperty(
        'video-aspect-override',
        ratio == null ? 'no' : ratio.toStringAsFixed(6),
      );
    } catch (_) {
      // The engine may not be ready yet; the next stretch press retries.
    }
  }

  String _percent(double scale) => '${(scale * 100).round()}%';
}
