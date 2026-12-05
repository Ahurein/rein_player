import 'package:bitsdojo_window/bitsdojo_window.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/utils/device/rp_device_utils.dart';
import 'package:window_manager/window_manager.dart';

class WindowActionsController extends GetxController {
  static WindowActionsController get to => Get.find();

  final Rx<bool> isPinned = false.obs;
  final Rx<bool> isFullScreenMode = false.obs;

  bool isMaximize = false;

  Future<void> togglePin() async {
    isPinned.value = !isPinned.value;
    await windowManager.setAlwaysOnTop(isPinned.value);
  }

  void minimizeWindow() {
    windowManager.minimize();
  }

  void maximizeWindow() {
    windowManager.maximize();
  }

  void maximizeOrRestoreWindow() {
    isMaximize = !isMaximize;
    appWindow.maximizeOrRestore();
  }

  /// Toggles true fullscreen (the window covers the whole screen with no
  /// window manager decorations). The window manager state is the source of
  /// truth, so a stale local flag can never turn this into a plain maximize.
  Future<void> toggleFullScreenWindow() async {
    final isFullScreen = await windowManager.isFullScreen();
    await _setFullScreenWindow(!isFullScreen);
  }

  Future<void> exitFullscreen() async {
    if (await windowManager.isFullScreen()) {
      await _setFullScreenWindow(false);
    } else {
      isFullScreenMode.value = false;
    }
  }

  Future<void> _setFullScreenWindow(bool enable) async {
    isFullScreenMode.value = enable;
    isPinned.value = enable;

    if (RpDeviceUtils.isMacOS()) {
      await windowManager.setTitleBarStyle(
        enable ? TitleBarStyle.hidden : TitleBarStyle.normal,
      );
    }

    // A maximized window is not a fullscreen one, and some window managers
    // keep treating the fullscreen request as a maximize while it stays
    // maximized. Clear that state first so the request really goes fullscreen.
    if (enable && await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    }

    await windowManager.setFullScreen(enable);
    await windowManager.setAlwaysOnTop(isPinned.value);

    // Some window managers apply the request asynchronously; mirror what the
    // window actually reports instead of trusting the optimistic flag.
    isFullScreenMode.value = await windowManager.isFullScreen();
  }

  void closeWindow() async {
    await VolumeController.to.dumpVolumeToStorage();
    windowManager.close();
  }

  void toggleWindowSize() async {
    if (await windowManager.isFullScreen()) {
      await exitFullscreen();
    } else {
      appWindow.maximizeOrRestore();
    }
  }
}
