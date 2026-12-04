import 'package:get/get.dart';

/// Toggles the playback information overlay (Tab by default).
class PlaybackInfoController extends GetxController {
  static PlaybackInfoController get to => Get.find();

  final RxBool isVisible = false.obs;

  void toggle() {
    isVisible.value = !isVisible.value;
  }
}
