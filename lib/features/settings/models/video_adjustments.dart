import 'package:rein_player/utils/constants/rp_keys.dart';

/// Model describing the mpv video equalizer adjustments.
///
/// All values are in percent, matching mpv's `brightness`, `contrast`,
/// `saturation` and `hue` properties: `-100` .. `100`, where `0` means the
/// original video colours.
class VideoAdjustments {
  /// mpv's video equalizer properties are documented for the -100..100 range.
  static const double minValue = -100.0;
  static const double maxValue = 100.0;

  /// Keyboard / button adjustment step in percent.
  static const double step = 1.0;

  final double brightness;
  final double contrast;
  final double saturation;
  final double hue;

  const VideoAdjustments({
    this.brightness = 0.0,
    this.contrast = 0.0,
    this.saturation = 0.0,
    this.hue = 0.0,
  });

  /// Safely clamps a stored/typed value to the mpv supported range.
  static double clampValue(double value) {
    if (value.isNaN || value.isInfinite) return 0.0;
    return value.clamp(minValue, maxValue).toDouble();
  }

  /// Creates adjustments from persisted data.
  ///
  /// Missing, malformed or out-of-range values fall back to their defaults so
  /// that old or corrupted configuration files never break playback.
  factory VideoAdjustments.fromJson(dynamic json) {
    if (json is! Map) return const VideoAdjustments();

    double read(String key) {
      final value = json[key];
      if (value is num) return clampValue(value.toDouble());
      return 0.0;
    }

    return VideoAdjustments(
      brightness: read(RpKeysConstants.videoBrightnessKey),
      contrast: read(RpKeysConstants.videoContrastKey),
      saturation: read(RpKeysConstants.videoSaturationKey),
      hue: read(RpKeysConstants.videoHueKey),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      RpKeysConstants.videoBrightnessKey: brightness,
      RpKeysConstants.videoContrastKey: contrast,
      RpKeysConstants.videoSaturationKey: saturation,
      RpKeysConstants.videoHueKey: hue,
    };
  }

  VideoAdjustments copyWith({
    double? brightness,
    double? contrast,
    double? saturation,
    double? hue,
  }) {
    return VideoAdjustments(
      brightness: clampValue(brightness ?? this.brightness),
      contrast: clampValue(contrast ?? this.contrast),
      saturation: clampValue(saturation ?? this.saturation),
      hue: clampValue(hue ?? this.hue),
    );
  }

  bool get isDefault =>
      brightness == 0 && contrast == 0 && saturation == 0 && hue == 0;

  @override
  bool operator ==(Object other) {
    return other is VideoAdjustments &&
        other.brightness == brightness &&
        other.contrast == contrast &&
        other.saturation == saturation &&
        other.hue == hue;
  }

  @override
  int get hashCode =>
      Object.hash(brightness, contrast, saturation, hue);
}
