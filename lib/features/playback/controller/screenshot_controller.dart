import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/player_osd_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

/// Captures the current decoded video frame (not the application window) and
/// stores it at the original video resolution.
class ScreenshotController extends GetxController {
  static ScreenshotController get to => Get.find();

  final storage = RpLocalStorage();

  final RxString outputDirectory = ''.obs;

  Player get player => VideoPlayer.getInstance.player;

  @override
  void onInit() {
    super.onInit();
    _loadDirectory();
  }

  Future<void> _loadDirectory() async {
    try {
      final saved =
          storage.readData<String>(RpKeysConstants.screenshotDirectoryKey);
      if (saved != null && saved.trim().isNotEmpty) {
        outputDirectory.value = saved;
      }
    } catch (_) {
      // Ignore malformed configuration.
    }
  }

  Future<String> _resolveDirectory() async {
    final configured = outputDirectory.value.trim();
    if (configured.isNotEmpty) return configured;

    final home = Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        '';
    if (home.isEmpty) {
      return Directory.systemTemp.path;
    }
    return path.join(home, 'Pictures', 'ReinPlayer');
  }

  Future<void> setOutputDirectory(String directory) async {
    outputDirectory.value = directory;
    try {
      await storage.saveData(
        RpKeysConstants.screenshotDirectoryKey,
        directory,
      );
    } catch (_) {
      // Not fatal.
    }
  }

  Future<void> pickOutputDirectory() async {
    final selected = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Select screenshot folder',
    );
    if (selected != null && selected.isNotEmpty) {
      await setOutputDirectory(selected);
      RpSnackbar.success(
        title: 'Screenshot folder',
        message: selected,
      );
    }
  }

  /// Saves a PNG of the current frame. Returns the saved file, or null when
  /// there is no controllable mpv video to capture.
  Future<File?> capture() async {
    if (VideoAndControlController.to.currentVideo.value == null) {
      RpSnackbar.warning(message: 'No video is playing');
      return null;
    }

    if (player.platform is! NativePlayer) {
      RpSnackbar.error(message: 'Screenshots are not supported on this platform');
      return null;
    }

    try {
      final bytes = await player.screenshot(format: 'image/png');
      if (bytes == null || bytes.isEmpty) {
        RpSnackbar.error(message: 'Could not capture the current frame');
        return null;
      }

      final directoryPath = await _resolveDirectory();
      final directory = Directory(directoryPath);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final video = VideoAndControlController.to.currentVideo.value!;
      final baseName = path.basenameWithoutExtension(video.location);
      final safeName = baseName
          .replaceAll(RegExp(r'[^\w\-. ]'), '_')
          .replaceAll(RegExp(r'\s+'), '_');
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .replaceAll('.', '-');
      final file = File(
        path.join(directory.path, '${safeName}_$timestamp.png'),
      );
      await file.writeAsBytes(bytes, flush: true);

      PlayerOsdController.to.show(
        'Screenshot saved',
        icon: Icons.camera_alt,
      );
      RpSnackbar.success(
        title: 'Screenshot saved',
        message: file.path,
      );
      return file;
    } catch (e) {
      RpSnackbar.error(message: 'Screenshot failed: $e');
      return null;
    }
  }
}
