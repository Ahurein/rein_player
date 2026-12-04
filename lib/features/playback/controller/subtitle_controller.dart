import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/player_osd_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

import '../../settings/models/settings.dart';

class SubtitleController extends GetxController {
  static SubtitleController get to => Get.find();

  final storage = RpLocalStorage();

  final player = VideoAndControlController.to.videoPlayerController.player;

  RxBool isSubtitleEnabled = false.obs;
  String currentSubtitleContent = "";

  /// Subtitle timing offset in seconds (mpv `sub-delay`).
  /// Positive values make subtitles appear later.
  final RxDouble subtitleDelay = 0.0.obs;

  static const double delayStep = 0.5;
  static const double maxDelay = 60.0;

  @override
  void onInit() async {
    super.onInit();
    final settingsData = await storage.readData(RpKeysConstants.settingsKey);
    if (settingsData != null) {
      final settings = Settings.fromJson((settingsData));
      isSubtitleEnabled.value = settings.isSubtitleEnabled;
    }
    await _loadDelay();
  }

  Future<void> _loadDelay() async {
    try {
      final saved = storage.readData<num>(RpKeysConstants.subtitleDelayKey);
      if (saved != null) {
        subtitleDelay.value = _clampDelay(saved.toDouble());
      }
    } catch (_) {
      subtitleDelay.value = 0;
    }
    await applyDelay();
  }

  double _clampDelay(double value) {
    if (value.isNaN || value.isInfinite) return 0;
    return value.clamp(-maxDelay, maxDelay).toDouble();
  }

  /// Pushes the subtitle delay to mpv. Called after loading a new file too.
  Future<void> applyDelay() async {
    final platform = player.platform;
    if (platform is NativePlayer) {
      try {
        await platform.setProperty(
          'sub-delay',
          subtitleDelay.value.toStringAsFixed(3),
        );
      } catch (_) {
        // Engine not ready yet.
      }
    }
  }

  Future<void> adjustDelay(double delta) async {
    subtitleDelay.value = _clampDelay(subtitleDelay.value + delta);
    await applyDelay();
    await _persistDelay();
    PlayerOsdController.to.show(
      'Subtitle delay $delayFormatted',
      icon: Icons.sync_alt,
    );
  }

  Future<void> setDelay(double seconds) async {
    subtitleDelay.value = _clampDelay(seconds);
    await applyDelay();
    await _persistDelay();
  }

  Future<void> resetDelay() async {
    subtitleDelay.value = 0;
    await applyDelay();
    await _persistDelay();
    PlayerOsdController.to.show(
      'Subtitle delay reset',
      icon: Icons.restart_alt,
    );
  }

  String get delayFormatted {
    final sign = subtitleDelay.value > 0 ? '+' : '';
    return '$sign${subtitleDelay.value.toStringAsFixed(2)} s';
  }

  Future<void> _persistDelay() async {
    try {
      await storage.saveData(
        RpKeysConstants.subtitleDelayKey,
        subtitleDelay.value,
      );
    } catch (_) {
      // Ignore storage errors during playback.
    }
  }

  /// load subtitle from file system
  void loadSubtitle() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['srt', 'vtt', 'ass', 'ssa'],
      allowMultiple: false,
    );

    if (result != null) {
      String filePath = result.files.single.path!;
      final file = File(filePath);
      final content = await file.readAsString();
      log(content);

      final extension = filePath.split(".").last.toLowerCase();
      if (extension == "srt" ||
          extension == "vtt" ||
          extension == "ass" ||
          extension == "ssa") {
        currentSubtitleContent = content;
        isSubtitleEnabled.value = true;
        await player.setSubtitleTrack(SubtitleTrack.data(content));
        RpSnackbar.success(
          title: LocaleKeys.snackSubtitleLoaded.tr,
          message: LocaleKeys.snackSubtitleLoadedMsg.tr,
        );
      } else {
        RpSnackbar.error(
          message: LocaleKeys.snackSubtitleFormatError.tr,
        );
      }
    }
  }

  Future<void> disableSubtitle() async {
    isSubtitleEnabled.value = false;
    await player.setSubtitleTrack(SubtitleTrack.no());
  }

  /// toggle subtitle
  void toggleSubtitle() async {
    if (isSubtitleEnabled.value) {
      isSubtitleEnabled.value = false;
      await disableSubtitle();
    } else {
      isSubtitleEnabled.value = true;
      if (currentSubtitleContent.isNotEmpty) {
        await player
            .setSubtitleTrack(SubtitleTrack.data(currentSubtitleContent));
      } else {
        await player.setSubtitleTrack(SubtitleTrack.auto());
      }
    }
    PlayerOsdController.to.show(
      isSubtitleEnabled.value ? 'Subtitles on' : 'Subtitles off',
      icon: Icons.subtitles,
    );

    final settings = SettingsController.to.settings;
    settings.isSubtitleEnabled = isSubtitleEnabled.value;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
  }
}
