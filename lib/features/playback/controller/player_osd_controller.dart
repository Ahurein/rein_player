import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Small, temporary on-screen feedback used by the playback adjustments
/// (like PotPlayer's status OSD).
class PlayerOsdController extends GetxController {
  static PlayerOsdController get to => Get.find();

  final RxString message = ''.obs;
  final RxBool isVisible = false.obs;
  final Rx<IconData> icon = Icons.tune.obs;

  Timer? _timer;

  void show(
    String text, {
    IconData icon = Icons.tune,
    Duration duration = const Duration(milliseconds: 1500),
  }) {
    message.value = text;
    this.icon.value = icon;
    isVisible.value = true;

    _timer?.cancel();
    _timer = Timer(duration, () {
      isVisible.value = false;
    });
  }

  void hide() {
    _timer?.cancel();
    isVisible.value = false;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
