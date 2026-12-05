import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/audio_sync_controller.dart';
import 'package:rein_player/features/playback/controller/bookmark_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_info_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/features/playback/controller/player_osd_controller.dart';
import 'package:rein_player/features/playback/controller/screenshot_controller.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/video_stretch_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/player_frame/controller/navigation_context_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/player_frame/models/shortcut_modifiers.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';
import 'package:rein_player/features/settings/controller/subtitle_styling_controller.dart';
import 'package:rein_player/features/settings/controller/video_adjustments_controller.dart';
import 'package:rein_player/features/settings/views/keyboard_bindings_modal.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class KeyboardController extends GetxController {
  static KeyboardController get to => Get.find();

  /// Handles a raw key event. Returns `true` when the event was consumed so it
  /// does not reach focus traversal / button activation.
  bool handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    // Check if shortcuts are enabled
    if (!KeyboardPreferencesController.to.shortcutsEnabled.value) {
      return false;
    }

    // Never hijack keys while the user types into a text field or while a
    // dialog / settings panel is on top of the player.
    if (_isTextInputFocused() || _isDialogOpen()) return false;

    final keyPrefs = KeyboardPreferencesController.to;
    final action = keyPrefs.resolveAction(
      event.logicalKey,
      activeShortcutModifiers(),
    );
    if (action == null) return false;

    unawaited(_execute(action));
    return true;
  }

  bool _isTextInputFocused() {
    final focusedContext = FocusManager.instance.primaryFocus?.context;
    if (focusedContext == null) return false;

    bool isEditable(Element? element) {
      if (element == null) return false;
      var found = element.widget is EditableText;
      if (found) return true;
      element.visitAncestorElements((ancestor) {
        if (ancestor.widget is EditableText) {
          found = true;
          return false;
        }
        return true;
      });
      return found;
    }

    return isEditable(focusedContext is Element ? focusedContext : null);
  }

  bool _isDialogOpen() {
    if (Get.isDialogOpen ?? false) return true;
    try {
      final context = Get.context;
      if (context == null) return false;
      final route = ModalRoute.of(context);
      return route != null && !route.isCurrent;
    } catch (_) {
      return false;
    }
  }

  Future<void> _execute(String action) async {
    final actionContext = NavigationContextController.to.currentContext.value;

    switch (action) {
      case 'play_pause':
        if (actionContext == ActionContext.playlist) {
          if (AlbumContentController.to.selectedIndex.value >= 0) {
            AlbumContentController.to.playSelectedItem();
          } else {
            await ControlsController.to.player.seek(Duration.zero);
          }
        } else {
          ControlsController.to.pauseOrPlay();
        }
        return;

      // Enter always toggles the app fullscreen, regardless of which panel
      // currently has focus.
      case 'toggle_maximize_window':
        WindowActionsController.to.toggleFullScreenWindow();
        return;

      // Esc only leaves fullscreen; it never enters it.
      case 'toggle_fullscreen':
        WindowActionsController.to.exitFullscreen();
        return;

      case 'seek_backward':
        await ControlsController.to.seekBackward();
        return;
      case 'seek_forward':
        await ControlsController.to.seekForward();
        return;
      case 'big_seek_backward':
        await ControlsController.to.bigSeekBackward();
        return;
      case 'big_seek_forward':
        await ControlsController.to.bigSeekForward();
        return;

      case 'volume_up':
        if (actionContext == ActionContext.player) {
          final currentVolume = VolumeController.to.currentVolume.value;
          final volumeToSet = currentVolume + 0.1;
          if (volumeToSet > 1) {
            VolumeController.to.updateVolume(1);
          } else {
            VolumeController.to.updateVolume(volumeToSet);
          }
        } else if (actionContext == ActionContext.playlist) {
          AlbumContentController.to.selectPreviousItem();
        }
        return;

      case 'volume_down':
        if (actionContext == ActionContext.player) {
          final currentVolume = VolumeController.to.currentVolume.value;
          final volumeToSet = currentVolume - 0.1;
          if (volumeToSet < 0) {
            VolumeController.to.updateVolume(0);
          } else {
            VolumeController.to.updateVolume(volumeToSet);
          }
        } else if (actionContext == ActionContext.playlist) {
          AlbumContentController.to.selectNextItem();
        }
        return;

      case 'toggle_mute':
        VolumeController.to.toggleVolumeMuteState();
        return;

      case 'toggle_subtitle':
      case 'toggle_subtitle_visibility':
        SubtitleController.to.toggleSubtitle();
        return;

      case 'toggle_playlist':
        PlaylistController.to.togglePlaylistWindow();
        if (PlaylistController.to.isPlaylistWindowOpened.value) {
          NavigationContextController.to.switchToPlaylist();
        }
        return;

      case 'toggle_developer_log':
        DeveloperLogController.to.toggleVisibility();
        return;

      case 'toggle_keyboard_bindings':
        Get.dialog(const KeyboardBindingsModal());
        return;

      case 'decrease_speed':
        PlaybackSpeedController.to.decreaseSpeed();
        return;
      case 'increase_speed':
        PlaybackSpeedController.to.increaseSpeed();
        return;
      case 'reset_speed':
        PlaybackSpeedController.to.resetSpeed();
        return;

      case 'next_track':
        await AlbumContentController.to.goNextItemInPlaylist();
        return;
      case 'previous_track':
        AlbumContentController.to.goPreviousItemInPlaylist();
        return;

      case 'delete_and_skip':
        final success =
            await AlbumContentController.to.deleteCurrentItemAndSkip();
        if (success) {
          RpSnackbar.success(
            title: LocaleKeys.snackDeleted.tr,
            message: LocaleKeys.snackDeletedAndSkipped.tr,
          );
        } else {
          RpSnackbar.error(message: LocaleKeys.snackFailedDeleteFile.tr);
        }
        return;

      case 'shuffle_playlist':
        AlbumContentController.to.shufflePlaylistContent();
        RpSnackbar.success(
          title: LocaleKeys.snackPlaylistShuffled.tr,
          message: LocaleKeys.snackPlaylistShuffledMsg.tr,
        );
        return;

      case 'add_bookmark':
        await BookmarkController.to.addBookmark();
        return;
      case 'next_bookmark':
        await BookmarkController.to.jumpToNextBookmark();
        return;
      case 'previous_bookmark':
        await BookmarkController.to.jumpToPreviousBookmark();
        return;
      case 'toggle_bookmark_list':
        BookmarkController.to.toggleBookmarkOverlay();
        return;

      case 'add_ab_loop_segment':
        ABLoopController.to.addSegmentAtCurrentPosition();
        return;
      case 'toggle_ab_loop_overlay':
        ABLoopController.to.toggleOverlay();
        return;
      case 'toggle_ab_loop_playback':
        ABLoopController.to.toggleABLoopPlayback();
        return;
      case 'previous_ab_loop_segment':
        await ABLoopController.to.jumpToPreviousSegment();
        return;
      case 'next_ab_loop_segment':
        await ABLoopController.to.jumpToNextSegment();
        return;
      case 'export_ab_loops':
        await ABLoopController.to.exportToPBF();
        return;

      // Video colour adjustments
      case 'brightness_down':
        await VideoAdjustmentsController.to.adjustBrightness(-1);
        return;
      case 'brightness_up':
        await VideoAdjustmentsController.to.adjustBrightness(1);
        return;
      case 'contrast_down':
        await VideoAdjustmentsController.to.adjustContrast(-1);
        return;
      case 'contrast_up':
        await VideoAdjustmentsController.to.adjustContrast(1);
        return;
      case 'saturation_down':
        await VideoAdjustmentsController.to.adjustSaturation(-1);
        return;
      case 'saturation_up':
        await VideoAdjustmentsController.to.adjustSaturation(1);
        return;
      case 'hue_down':
        await VideoAdjustmentsController.to.adjustHue(-1);
        return;
      case 'hue_up':
        await VideoAdjustmentsController.to.adjustHue(1);
        return;
      case 'reset_video_adjustments':
        await VideoAdjustmentsController.to.resetAll();
        return;

      // PotPlayer-style frame stretching (numpad)
      case 'stretch_horizontal_up':
        await VideoStretchController.to.stretchHorizontalUp();
        return;
      case 'stretch_horizontal_down':
        await VideoStretchController.to.stretchHorizontalDown();
        return;
      case 'stretch_vertical_up':
        await VideoStretchController.to.stretchVerticalUp();
        return;
      case 'stretch_vertical_down':
        await VideoStretchController.to.stretchVerticalDown();
        return;
      case 'stretch_reset':
        await VideoStretchController.to.reset();
        return;

      // Subtitle synchronisation
      case 'subtitle_delay_down':
        await SubtitleController.to.adjustDelay(-0.5);
        return;
      case 'subtitle_delay_up':
        await SubtitleController.to.adjustDelay(0.5);
        return;
      case 'subtitle_delay_down_big':
        await SubtitleController.to.adjustDelay(-5.0);
        return;
      case 'subtitle_delay_up_big':
        await SubtitleController.to.adjustDelay(5.0);
        return;
      case 'subtitle_delay_reset':
        await SubtitleController.to.resetDelay();
        return;

      // Subtitle layout
      case 'subtitle_move_up':
        await SubtitleStylingController.to.moveUp();
        PlayerOsdController.to.show('Subtitles up', icon: Icons.arrow_upward);
        return;
      case 'subtitle_move_down':
        await SubtitleStylingController.to.moveDown();
        PlayerOsdController.to.show('Subtitles down', icon: Icons.arrow_downward);
        return;
      case 'subtitle_move_left':
        await SubtitleStylingController.to.moveLeft();
        PlayerOsdController.to.show('Subtitles left', icon: Icons.arrow_back);
        return;
      case 'subtitle_move_right':
        await SubtitleStylingController.to.moveRight();
        PlayerOsdController.to.show('Subtitles right', icon: Icons.arrow_forward);
        return;
      case 'subtitle_position_reset':
        await SubtitleStylingController.to.resetPosition();
        PlayerOsdController.to.show(
          'Subtitle position reset',
          icon: Icons.restart_alt,
        );
        return;
      case 'subtitle_font_size_up':
        await SubtitleStylingController.to.increaseFontSize();
        return;
      case 'subtitle_font_size_down':
        await SubtitleStylingController.to.decreaseFontSize();
        return;

      // Audio synchronisation
      case 'audio_delay_slower':
        await AudioSyncController.to.adjust(AudioSyncController.step);
        return;
      case 'audio_delay_faster':
        await AudioSyncController.to.adjust(-AudioSyncController.step);
        return;
      case 'audio_delay_reset':
        await AudioSyncController.to.reset();
        return;

      // Frames, screenshots and information
      case 'previous_frame':
        await ControlsController.to.stepFrame(forward: false);
        return;
      case 'next_frame':
        await ControlsController.to.stepFrame(forward: true);
        return;
      case 'screenshot':
        await ScreenshotController.to.capture();
        return;
      case 'playback_info':
        PlaybackInfoController.to.toggle();
        return;
    }

  }
}
