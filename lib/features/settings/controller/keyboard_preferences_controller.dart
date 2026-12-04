import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/player_frame/models/shortcut_modifiers.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';

class KeyboardPreferencesController extends GetxController {
  static KeyboardPreferencesController get to => Get.find();

  final storage = RpLocalStorage();

  final RxMap<String, LogicalKeyboardKey> keyBindings =
      <String, LogicalKeyboardKey>{}.obs;

  final RxBool shortcutsEnabled = true.obs;

  /// Actions the user explicitly disabled. They stay assigned but are ignored
  /// by the keyboard handler.
  final RxSet<String> disabledActions = <String>{}.obs;

  // Default keyboard bindings
  static const Map<String, LogicalKeyboardKey> defaultBindings = {
    'play_pause': LogicalKeyboardKey.space,
    'toggle_fullscreen': LogicalKeyboardKey.escape,
    'toggle_maximize_window': LogicalKeyboardKey.enter,
    'seek_backward': LogicalKeyboardKey.arrowLeft,
    'seek_forward': LogicalKeyboardKey.arrowRight,
    'big_seek_backward': LogicalKeyboardKey.arrowLeft, // With Shift
    'big_seek_forward': LogicalKeyboardKey.arrowRight, // With Shift
    'volume_up': LogicalKeyboardKey.arrowUp,
    'volume_down': LogicalKeyboardKey.arrowDown,
    'toggle_mute': LogicalKeyboardKey.keyM,
    'toggle_subtitle': LogicalKeyboardKey.keyH,
    'toggle_subtitle_visibility': LogicalKeyboardKey.keyH, // With Alt
    'toggle_playlist': LogicalKeyboardKey.keyP, // With Ctrl
    'toggle_developer_log': LogicalKeyboardKey.keyD, // With Ctrl
    'toggle_keyboard_bindings': LogicalKeyboardKey.keyK, // With Ctrl
    'decrease_speed': LogicalKeyboardKey.keyX,
    'increase_speed': LogicalKeyboardKey.keyC,
    'reset_speed': LogicalKeyboardKey.keyZ,
    'next_track': LogicalKeyboardKey.pageDown,
    'previous_track': LogicalKeyboardKey.pageUp,
    'delete_and_skip': LogicalKeyboardKey.delete, // With Shift
    'shuffle_playlist': LogicalKeyboardKey.keyS,
    'add_bookmark': LogicalKeyboardKey.keyB, // With Ctrl
    'next_bookmark': LogicalKeyboardKey.keyB,
    'previous_bookmark': LogicalKeyboardKey.keyB, // With Shift
    'toggle_bookmark_list': LogicalKeyboardKey.keyB, // With Ctrl+Shift
    'add_ab_loop_segment': LogicalKeyboardKey.keyL, // With Ctrl
    'toggle_ab_loop_overlay': LogicalKeyboardKey.keyL,
    'toggle_ab_loop_playback': LogicalKeyboardKey.keyL, // With Ctrl+Shift
    'previous_ab_loop_segment': LogicalKeyboardKey.bracketLeft,
    'next_ab_loop_segment': LogicalKeyboardKey.bracketRight,
    'export_ab_loops': LogicalKeyboardKey.keyE, // With Ctrl+Shift

    // Video colour adjustments
    'brightness_down': LogicalKeyboardKey.keyW,
    'brightness_up': LogicalKeyboardKey.keyE,
    'contrast_down': LogicalKeyboardKey.keyR,
    'contrast_up': LogicalKeyboardKey.keyT,
    'saturation_down': LogicalKeyboardKey.keyY,
    'saturation_up': LogicalKeyboardKey.keyU,
    'hue_down': LogicalKeyboardKey.keyI,
    'hue_up': LogicalKeyboardKey.keyO,
    'reset_video_adjustments': LogicalKeyboardKey.keyQ,

    // Frame stretching (PotPlayer numpad layout)
    'stretch_horizontal_up': LogicalKeyboardKey.numpad6,
    'stretch_horizontal_down': LogicalKeyboardKey.numpad4,
    'stretch_vertical_up': LogicalKeyboardKey.numpad8,
    'stretch_vertical_down': LogicalKeyboardKey.numpad2,
    'stretch_reset': LogicalKeyboardKey.numpad5,

    // Subtitle synchronisation
    'subtitle_delay_down': LogicalKeyboardKey.comma,
    'subtitle_delay_up': LogicalKeyboardKey.period,
    'subtitle_delay_down_big': LogicalKeyboardKey.comma, // With Ctrl
    'subtitle_delay_up_big': LogicalKeyboardKey.period, // With Ctrl
    'subtitle_delay_reset': LogicalKeyboardKey.slash,

    // Subtitle layout
    'subtitle_move_up': LogicalKeyboardKey.arrowUp, // With Alt
    'subtitle_move_down': LogicalKeyboardKey.arrowDown, // With Alt
    'subtitle_move_left': LogicalKeyboardKey.arrowLeft, // With Alt
    'subtitle_move_right': LogicalKeyboardKey.arrowRight, // With Alt
    'subtitle_position_reset': LogicalKeyboardKey.home, // With Alt
    'subtitle_font_size_up': LogicalKeyboardKey.pageUp, // With Alt
    'subtitle_font_size_down': LogicalKeyboardKey.pageDown, // With Alt

    // Audio synchronisation
    'audio_delay_slower': LogicalKeyboardKey.comma, // With Shift
    'audio_delay_faster': LogicalKeyboardKey.period, // With Shift
    'audio_delay_reset': LogicalKeyboardKey.slash, // With Shift

    // Frames, screenshots, information
    'previous_frame': LogicalKeyboardKey.keyD,
    'next_frame': LogicalKeyboardKey.keyF,
    'screenshot': LogicalKeyboardKey.keyK,
    'playback_info': LogicalKeyboardKey.tab,
  };

  /// Required modifiers per action. Actions missing from this map require no
  /// modifier.
  static const Map<String, Set<ShortcutModifier>> defaultModifiers = {
    'big_seek_backward': {ShortcutModifier.shift},
    'big_seek_forward': {ShortcutModifier.shift},
    'toggle_playlist': {ShortcutModifier.control},
    'toggle_developer_log': {ShortcutModifier.control},
    'toggle_keyboard_bindings': {ShortcutModifier.control},
    'delete_and_skip': {ShortcutModifier.shift},
    'add_bookmark': {ShortcutModifier.control},
    'previous_bookmark': {ShortcutModifier.shift},
    'toggle_bookmark_list': {
      ShortcutModifier.control,
      ShortcutModifier.shift,
    },
    'add_ab_loop_segment': {ShortcutModifier.control},
    'toggle_ab_loop_playback': {
      ShortcutModifier.control,
      ShortcutModifier.shift,
    },
    'export_ab_loops': {ShortcutModifier.control, ShortcutModifier.shift},
    'subtitle_delay_down_big': {ShortcutModifier.control},
    'subtitle_delay_up_big': {ShortcutModifier.control},
    'subtitle_move_up': {ShortcutModifier.alt},
    'subtitle_move_down': {ShortcutModifier.alt},
    'subtitle_move_left': {ShortcutModifier.alt},
    'subtitle_move_right': {ShortcutModifier.alt},
    'subtitle_position_reset': {ShortcutModifier.alt},
    'subtitle_font_size_up': {ShortcutModifier.alt},
    'subtitle_font_size_down': {ShortcutModifier.alt},
    'toggle_subtitle_visibility': {ShortcutModifier.alt},
    'audio_delay_slower': {ShortcutModifier.shift},
    'audio_delay_faster': {ShortcutModifier.shift},
    'audio_delay_reset': {ShortcutModifier.shift},
  };

  // Action descriptions for UI
  static Map<String, String> get actionDescriptions => {
        'play_pause': LocaleKeys.kbdPlayPause.tr,
        'toggle_fullscreen': LocaleKeys.kbdExitFullscreen.tr,
        'toggle_maximize_window': LocaleKeys.kbdEnterFullscreen.tr,
        'seek_backward': LocaleKeys.kbdSeekBackward.tr,
        'seek_forward': LocaleKeys.kbdSeekForward.tr,
        'big_seek_backward': LocaleKeys.kbdBigSeekBackward.tr,
        'big_seek_forward': LocaleKeys.kbdBigSeekForward.tr,
        'volume_up': LocaleKeys.kbdVolumeUp.tr,
        'volume_down': LocaleKeys.kbdVolumeDown.tr,
        'toggle_mute': LocaleKeys.kbdToggleMute.tr,
        'toggle_subtitle': LocaleKeys.kbdToggleSubtitles.tr,
        'toggle_subtitle_visibility': LocaleKeys.kbdToggleSubtitleVisibility.tr,
        'exit_fullscreen': LocaleKeys.kbdExitFullscreen.tr,
        'toggle_playlist': LocaleKeys.kbdTogglePlaylist.tr,
        'toggle_developer_log': LocaleKeys.kbdToggleDeveloperLog.tr,
        'toggle_keyboard_bindings': LocaleKeys.kbdToggleKeyboardBindings.tr,
        'decrease_speed': LocaleKeys.kbdDecreaseSpeed.tr,
        'increase_speed': LocaleKeys.kbdIncreaseSpeed.tr,
        'reset_speed': LocaleKeys.kbdResetSpeed.tr,
        'next_track': LocaleKeys.kbdNextTrack.tr,
        'previous_track': LocaleKeys.kbdPreviousTrack.tr,
        'delete_and_skip': LocaleKeys.kbdDeleteAndSkip.tr,
        'shuffle_playlist': LocaleKeys.kbdShufflePlaylist.tr,
        'add_bookmark': LocaleKeys.kbdAddBookmark.tr,
        'next_bookmark': LocaleKeys.kbdNextBookmark.tr,
        'previous_bookmark': LocaleKeys.kbdPreviousBookmark.tr,
        'toggle_bookmark_list': LocaleKeys.kbdToggleBookmarkList.tr,
        'add_ab_loop_segment': LocaleKeys.kbdAddAbLoopSegment.tr,
        'toggle_ab_loop_overlay': LocaleKeys.kbdToggleAbLoopOverlay.tr,
        'toggle_ab_loop_playback': LocaleKeys.kbdToggleAbLoopPlayback.tr,
        'previous_ab_loop_segment': LocaleKeys.kbdPreviousAbLoopSegment.tr,
        'next_ab_loop_segment': LocaleKeys.kbdNextAbLoopSegment.tr,
        'export_ab_loops': LocaleKeys.kbdExportAbLoops.tr,
        'brightness_down': LocaleKeys.kbdBrightnessDown.tr,
        'brightness_up': LocaleKeys.kbdBrightnessUp.tr,
        'contrast_down': LocaleKeys.kbdContrastDown.tr,
        'contrast_up': LocaleKeys.kbdContrastUp.tr,
        'saturation_down': LocaleKeys.kbdSaturationDown.tr,
        'saturation_up': LocaleKeys.kbdSaturationUp.tr,
        'hue_down': LocaleKeys.kbdHueDown.tr,
        'hue_up': LocaleKeys.kbdHueUp.tr,
        'reset_video_adjustments': LocaleKeys.kbdResetVideoAdjustments.tr,
        'stretch_horizontal_up': LocaleKeys.kbdStretchHorizontalUp.tr,
        'stretch_horizontal_down': LocaleKeys.kbdStretchHorizontalDown.tr,
        'stretch_vertical_up': LocaleKeys.kbdStretchVerticalUp.tr,
        'stretch_vertical_down': LocaleKeys.kbdStretchVerticalDown.tr,
        'stretch_reset': LocaleKeys.kbdStretchReset.tr,
        'subtitle_delay_down': LocaleKeys.kbdSubtitleDelayDown.tr,
        'subtitle_delay_up': LocaleKeys.kbdSubtitleDelayUp.tr,
        'subtitle_delay_down_big': LocaleKeys.kbdSubtitleDelayDownBig.tr,
        'subtitle_delay_up_big': LocaleKeys.kbdSubtitleDelayUpBig.tr,
        'subtitle_delay_reset': LocaleKeys.kbdSubtitleDelayReset.tr,
        'subtitle_move_up': LocaleKeys.kbdSubtitleMoveUp.tr,
        'subtitle_move_down': LocaleKeys.kbdSubtitleMoveDown.tr,
        'subtitle_move_left': LocaleKeys.kbdSubtitleMoveLeft.tr,
        'subtitle_move_right': LocaleKeys.kbdSubtitleMoveRight.tr,
        'subtitle_position_reset': LocaleKeys.kbdSubtitlePositionReset.tr,
        'subtitle_font_size_up': LocaleKeys.kbdSubtitleFontSizeUp.tr,
        'subtitle_font_size_down': LocaleKeys.kbdSubtitleFontSizeDown.tr,
        'audio_delay_slower': LocaleKeys.kbdAudioDelaySlower.tr,
        'audio_delay_faster': LocaleKeys.kbdAudioDelayFaster.tr,
        'audio_delay_reset': LocaleKeys.kbdAudioDelayReset.tr,
        'previous_frame': LocaleKeys.kbdPreviousFrame.tr,
        'next_frame': LocaleKeys.kbdNextFrame.tr,
        'screenshot': LocaleKeys.kbdScreenshot.tr,
        'playback_info': LocaleKeys.kbdPlaybackInfo.tr,
      };

  @override
  void onInit() {
    super.onInit();
    loadKeyBindings();
  }

  Future<void> loadKeyBindings() async {
    try {
      final savedBindings =
          storage.readData<Map>(RpKeysConstants.keyboardBindingsKey);

      // Load shortcuts enabled state
      final savedEnabled = storage.readData<bool>(
          RpKeysConstants.keyboardShortcutsEnabledKey);
      shortcutsEnabled.value = savedEnabled ?? true;

      final savedDisabled = storage.readData(
          RpKeysConstants.disabledKeyboardShortcutsKey);
      if (savedDisabled is List) {
        disabledActions.assignAll(savedDisabled.whereType<String>());
      }

      if (savedBindings != null) {
        // Convert saved data back to LogicalKeyboardKey objects
        for (String action in defaultBindings.keys) {
          final keyCode = savedBindings[action];
          if (keyCode is int) {
            final key = LogicalKeyboardKey.findKeyByKeyId(keyCode);
            if (key != null) {
              keyBindings[action] = key;
            } else {
              keyBindings[action] = defaultBindings[action]!;
            }
          } else {
            keyBindings[action] = defaultBindings[action]!;
          }
        }
      } else {
        keyBindings.addAll(defaultBindings);
      }
      update();
    } catch (e) {
      keyBindings.addAll(defaultBindings);
      update();
    }
  }

  Future<void> saveKeyBindings() async {
    try {
      final Map<String, int> saveData = {};
      for (String action in keyBindings.keys) {
        saveData[action] = keyBindings[action]!.keyId;
      }
      await storage.saveData(RpKeysConstants.keyboardBindingsKey, saveData);
    } catch (e) {
      // do nothing
    }
  }

  /// Modifiers required to trigger [action].
  Set<ShortcutModifier> modifiersFor(String action) {
    return defaultModifiers[action] ?? const <ShortcutModifier>{};
  }

  bool isActionEnabled(String action) => !disabledActions.contains(action);

  Future<void> setActionEnabled(String action, bool enabled) async {
    if (enabled) {
      disabledActions.remove(action);
    } else {
      disabledActions.add(action);
    }
    try {
      await storage.saveData(
        RpKeysConstants.disabledKeyboardShortcutsKey,
        disabledActions.toList(),
      );
    } catch (_) {
      // do nothing
    }
    update();
  }

  /// Modifiers required by an action according to the shipped defaults.
  static Set<ShortcutModifier> defaultModifiersFor(String action) {
    return defaultModifiers[action] ?? const <ShortcutModifier>{};
  }

  /// Pure resolver used by both the app and the tests. Actions are checked in
  /// the declaration order of [defaultBindings] so older, user-defined
  /// bindings keep precedence over newly introduced defaults.
  static String? resolveActionFrom({
    required Map<String, LogicalKeyboardKey> bindings,
    required Set<String> disabledActions,
    required LogicalKeyboardKey key,
    required Set<ShortcutModifier> modifiers,
  }) {
    for (final action in defaultBindings.keys) {
      final binding = bindings[action];
      if (binding == null) continue;
      if (disabledActions.contains(action)) continue;
      if (shortcutMatches(
        bindingKey: binding,
        bindingModifiers: defaultModifiersFor(action),
        pressedKey: key,
        pressedModifiers: modifiers,
      )) {
        return action;
      }
    }
    return null;
  }

  /// Modifier-aware conflict lookup, also available as a pure helper.
  static String? actionForKeyFrom({
    required Map<String, LogicalKeyboardKey> bindings,
    required LogicalKeyboardKey key,
    Set<ShortcutModifier>? modifiers,
  }) {
    final normalized = normalizeShortcutKey(key);
    for (final action in bindings.keys) {
      final binding = bindings[action];
      if (binding == null) continue;
      if (normalizeShortcutKey(binding) != normalized) continue;
      if (modifiers != null &&
          !_sameModifierSets(defaultModifiersFor(action), modifiers)) {
        continue;
      }
      return action;
    }
    return null;
  }

  static bool _sameModifierSets(Set<ShortcutModifier> a, Set<ShortcutModifier> b) {
    if (a.length != b.length) return false;
    return a.containsAll(b);
  }

  /// Resolves the action for a pressed key + modifiers, honouring disabled
  /// actions and exact modifier matching.
  String? resolveAction(
    LogicalKeyboardKey key,
    Set<ShortcutModifier> modifiers,
  ) {
    return resolveActionFrom(
      bindings: keyBindings,
      disabledActions: disabledActions,
      key: key,
      modifiers: modifiers,
    );
  }

  Future<void> updateKeyBinding(String action, LogicalKeyboardKey key) async {
    final normalizedKey = normalizeShortcutKey(key);
    final existingAction =
        getActionForKey(normalizedKey, modifiers: modifiersFor(action));
    if (existingAction != null && existingAction != action) {
      // Swap the keys
      final oldKey = keyBindings[action];
      if (oldKey != null) {
        keyBindings[action] = normalizedKey;
        keyBindings[existingAction] = oldKey;

        update();

        RpSnackbar.info(
          title: LocaleKeys.snackKeyBindingUpdated.tr,
          message: LocaleKeys.snackSwappedKeys.trArgsFmt([
            actionDescriptions[action] ?? '',
            actionDescriptions[existingAction] ?? '',
          ]),
        );
      }
    } else {
      keyBindings[action] = normalizedKey;

      update();

      RpSnackbar.success(
        title: LocaleKeys.snackKeyBindingUpdated.tr,
        message: LocaleKeys.snackKeyAssignedTo.trArgsFmt([
          actionDescriptions[action] ?? '',
          getShortcutDisplay(action),
        ]),
      );
    }

    await saveKeyBindings();
  }

  String? getActionForKey(
    LogicalKeyboardKey key, {
    Set<ShortcutModifier>? modifiers,
  }) {
    return actionForKeyFrom(
      bindings: keyBindings,
      key: key,
      modifiers: modifiers,
    );
  }

  Future<void> resetToDefaults() async {
    keyBindings.clear();
    keyBindings.addAll(defaultBindings);
    disabledActions.clear();

    update();

    await saveKeyBindings();
    try {
      await storage.saveData(
        RpKeysConstants.disabledKeyboardShortcutsKey,
        <String>[],
      );
    } catch (_) {
      // do nothing
    }

    RpSnackbar.success(
      title: LocaleKeys.snackResetComplete.tr,
      message: LocaleKeys.snackResetCompleteMsg.tr,
    );
  }

  String getKeyDisplayName(LogicalKeyboardKey key) {
    // Handle special keys
    if (key == LogicalKeyboardKey.space) return 'Space';
    if (key == LogicalKeyboardKey.enter) return 'Enter';
    if (key == LogicalKeyboardKey.escape) return 'Escape';
    if (key == LogicalKeyboardKey.arrowUp) return 'Arrow Up';
    if (key == LogicalKeyboardKey.arrowDown) return 'Arrow Down';
    if (key == LogicalKeyboardKey.arrowLeft) return 'Arrow Left';
    if (key == LogicalKeyboardKey.arrowRight) return 'Arrow Right';
    if (key == LogicalKeyboardKey.pageUp) return 'Page Up';
    if (key == LogicalKeyboardKey.pageDown) return 'Page Down';
    if (key == LogicalKeyboardKey.tab) return 'Tab';
    if (key == LogicalKeyboardKey.home) return 'Home';
    if (key == LogicalKeyboardKey.end) return 'End';
    if (key == LogicalKeyboardKey.comma) return ',';
    if (key == LogicalKeyboardKey.period) return '.';
    if (key == LogicalKeyboardKey.slash) return '/';

    // Numpad keys used by the PotPlayer-style frame stretch shortcuts.
    final numpadNames = <LogicalKeyboardKey, String>{
      LogicalKeyboardKey.numpad0: 'Num 0',
      LogicalKeyboardKey.numpad1: 'Num 1',
      LogicalKeyboardKey.numpad2: 'Num 2',
      LogicalKeyboardKey.numpad3: 'Num 3',
      LogicalKeyboardKey.numpad4: 'Num 4',
      LogicalKeyboardKey.numpad5: 'Num 5',
      LogicalKeyboardKey.numpad6: 'Num 6',
      LogicalKeyboardKey.numpad7: 'Num 7',
      LogicalKeyboardKey.numpad8: 'Num 8',
      LogicalKeyboardKey.numpad9: 'Num 9',
    };
    final numpadName = numpadNames[key];
    if (numpadName != null) return numpadName;

    // Handle bracket keys
    if (key == LogicalKeyboardKey.bracketLeft) return '[';
    if (key == LogicalKeyboardKey.bracketRight) return ']';
    if (key == LogicalKeyboardKey.delete) return 'Delete';

    // Handle letter keys
    if (key.keyLabel.length == 1) {
      return key.keyLabel.toUpperCase();
    }

    return key.keyLabel;
  }

  /// e.g. `Ctrl + Shift + E`.
  String getShortcutDisplay(String action) {
    final key = keyBindings[action];
    if (key == null) return LocaleKeys.keyboardUnassigned.tr;
    final modifier = modifierDisplayName(modifiersFor(action));
    final keyName = getKeyDisplayName(key);
    return modifier.isEmpty ? keyName : '$modifier + $keyName';
  }

  LogicalKeyboardKey? getKeyForAction(String action) {
    return keyBindings[action];
  }

  Future<void> toggleShortcuts(bool enabled) async {
    shortcutsEnabled.value = enabled;
    await storage.saveData(RpKeysConstants.keyboardShortcutsEnabledKey, enabled);
    update();
  }
}
