import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/models/video_adjustments.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

void main() {
  group('VideoAdjustments', () {
    test('defaults are neutral (original video colours)', () {
      const adjustments = VideoAdjustments();
      expect(adjustments.brightness, 0);
      expect(adjustments.contrast, 0);
      expect(adjustments.saturation, 0);
      expect(adjustments.hue, 0);
      expect(adjustments.isDefault, isTrue);
    });

    test('fromJson returns defaults for missing or invalid data', () {
      expect(VideoAdjustments.fromJson(null).isDefault, isTrue);
      expect(VideoAdjustments.fromJson('not a map').isDefault, isTrue);
      expect(
        VideoAdjustments.fromJson({
          RpKeysConstants.videoBrightnessKey: 'bright',
        }).brightness,
        0,
      );
    });

    test('fromJson clamps out of range values', () {
      final adjustments = VideoAdjustments.fromJson({
        RpKeysConstants.videoBrightnessKey: 500,
        RpKeysConstants.videoContrastKey: -500,
        RpKeysConstants.videoSaturationKey: double.nan,
        RpKeysConstants.videoHueKey: 42.5,
      });

      expect(adjustments.brightness, VideoAdjustments.maxValue);
      expect(adjustments.contrast, VideoAdjustments.minValue);
      expect(adjustments.saturation, 0);
      expect(adjustments.hue, 42.5);
    });

    test('copyWith clamps every channel to the mpv range', () {
      final adjustments = const VideoAdjustments().copyWith(
        brightness: 120,
        contrast: -120,
        saturation: 50,
        hue: -50,
      );

      expect(adjustments.brightness, VideoAdjustments.maxValue);
      expect(adjustments.contrast, VideoAdjustments.minValue);
      expect(adjustments.saturation, 50);
      expect(adjustments.hue, -50);
    });

    test('clampValue handles non finite values', () {
      expect(VideoAdjustments.clampValue(double.infinity), 0);
      expect(VideoAdjustments.clampValue(double.nan), 0);
      expect(VideoAdjustments.clampValue(12), 12);
    });

    test('toJson round trips through fromJson', () {
      const original = VideoAdjustments(
        brightness: 10,
        contrast: -20,
        saturation: 30,
        hue: -40,
      );

      expect(VideoAdjustments.fromJson(original.toJson()), original);
    });
  });
}
