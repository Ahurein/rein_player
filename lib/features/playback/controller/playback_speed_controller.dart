import 'dart:async';
import 'package:get/get.dart';
import 'package:rein_player/core/video_player.dart';

class PlaybackSpeedController extends GetxController {
  static PlaybackSpeedController get to => Get.find();

  static const double maxSpeed = 4.0;

  final List<double> speedOptions = [
    0.25,
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0,
    2.5,
    3.0,
    3.5,
    maxSpeed
  ];

  final RxInt currentSpeedIndex = 3.obs;

  final Rx<double> currentSpeed = 1.0.obs;

  final RxBool showOverlay = false.obs;

  Timer? _overlayTimer;

  void increaseSpeed() {
    if (currentSpeedIndex.value < speedOptions.length - 1) {
      currentSpeedIndex.value++;
      updateSpeed(speedOptions[currentSpeedIndex.value]);
    }
  }

  void decreaseSpeed() {
    if (currentSpeedIndex.value > 0) {
      currentSpeedIndex.value--;
      updateSpeed(speedOptions[currentSpeedIndex.value]);
    }
  }

  void resetSpeed() {
    final index = speedOptions.indexOf(1.0);
    currentSpeedIndex.value = index >= 0 ? index : 3;
    updateSpeed(1.0);
  }

  void updateSpeed(double speed) {
    speed = speed.clamp(speedOptions.first, maxSpeed);
    final index = speedOptions.indexOf(speed);
    if (index >= 0) currentSpeedIndex.value = index;
    currentSpeed.value = speed;
    VideoPlayer.getInstance.player.setRate(speed);

    showOverlay.value = true;

    _overlayTimer?.cancel();
    _overlayTimer = Timer(const Duration(seconds: 2), () {
      showOverlay.value = false;
    });
  }

  String get speedText => '${currentSpeed.value}x';
}
