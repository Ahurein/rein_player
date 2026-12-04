import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/player_frame/models/shortcut_modifiers.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';

void main() {
  final bindings = KeyboardPreferencesController.defaultBindings;
  const noModifiers = <ShortcutModifier>{};

  String? resolve(
    LogicalKeyboardKey key, [
    Set<ShortcutModifier> modifiers = noModifiers,
  ]) {
    return KeyboardPreferencesController.resolveActionFrom(
      bindings: bindings,
      disabledActions: const {},
      key: key,
      modifiers: modifiers,
    );
  }

  String combo(String action) {
    final modifiers =
        KeyboardPreferencesController.defaultModifiers[action] ?? const {};
    final names = modifiers.map((m) => m.name).toList()..sort();
    return '${names.join(',')}|${bindings[action]!.keyId}';
  }

  test('default bindings do not collide', () {
    final seen = <String, String>{};
    for (final action in bindings.keys) {
      final signature = combo(action);
      expect(
        seen.containsKey(signature),
        isFalse,
        reason: '$action collides with ${seen[signature]} ($signature)',
      );
      seen[signature] = action;
    }
  });

  test('plain comma and Shift+comma resolve to different actions', () {
    expect(resolve(LogicalKeyboardKey.comma), 'subtitle_delay_down');
    expect(
      resolve(LogicalKeyboardKey.comma, const {ShortcutModifier.shift}),
      'audio_delay_slower',
    );
  });

  test('Ctrl+period resolves to the large subtitle delay action', () {
    expect(
      resolve(LogicalKeyboardKey.period, const {ShortcutModifier.control}),
      'subtitle_delay_up_big',
    );
  });

  test('Alt+arrows move subtitles instead of changing volume', () {
    expect(
      resolve(LogicalKeyboardKey.arrowUp, const {ShortcutModifier.alt}),
      'subtitle_move_up',
    );
    expect(resolve(LogicalKeyboardKey.arrowUp), 'volume_up');
  });

  test('W/E/R/T/Y/U/I/O map to the video adjustments', () {
    final expected = {
      LogicalKeyboardKey.keyW: 'brightness_down',
      LogicalKeyboardKey.keyE: 'brightness_up',
      LogicalKeyboardKey.keyR: 'contrast_down',
      LogicalKeyboardKey.keyT: 'contrast_up',
      LogicalKeyboardKey.keyY: 'saturation_down',
      LogicalKeyboardKey.keyU: 'saturation_up',
      LogicalKeyboardKey.keyI: 'hue_down',
      LogicalKeyboardKey.keyO: 'hue_up',
    };
    expected.forEach((key, action) {
      expect(resolve(key), action);
    });
  });

  test('numpad keys stretch the frame like PotPlayer', () {
    expect(resolve(LogicalKeyboardKey.numpad6), 'stretch_horizontal_up');
    expect(resolve(LogicalKeyboardKey.numpad4), 'stretch_horizontal_down');
    expect(resolve(LogicalKeyboardKey.numpad8), 'stretch_vertical_up');
    expect(resolve(LogicalKeyboardKey.numpad2), 'stretch_vertical_down');
    expect(resolve(LogicalKeyboardKey.numpad5), 'stretch_reset');
  });

  test('frame, screenshot and info keys resolve', () {
    expect(resolve(LogicalKeyboardKey.keyD), 'previous_frame');
    expect(
      resolve(LogicalKeyboardKey.keyD, const {ShortcutModifier.control}),
      'toggle_developer_log',
    );
    expect(resolve(LogicalKeyboardKey.keyF), 'next_frame');
    expect(resolve(LogicalKeyboardKey.keyK), 'screenshot');
    expect(resolve(LogicalKeyboardKey.tab), 'playback_info');
  });

  test('disabled actions are not resolvable but keep their binding', () {
    expect(
      KeyboardPreferencesController.resolveActionFrom(
        bindings: bindings,
        disabledActions: const {'screenshot'},
        key: LogicalKeyboardKey.keyK,
        modifiers: noModifiers,
      ),
      isNull,
    );
    expect(bindings['screenshot'], LogicalKeyboardKey.keyK);
  });

  test('conflict lookup is modifier aware', () {
    expect(
      KeyboardPreferencesController.actionForKeyFrom(
        bindings: bindings,
        key: LogicalKeyboardKey.comma,
        modifiers: noModifiers,
      ),
      'subtitle_delay_down',
    );
    expect(
      KeyboardPreferencesController.actionForKeyFrom(
        bindings: bindings,
        key: LogicalKeyboardKey.comma,
        modifiers: const {ShortcutModifier.shift},
      ),
      'audio_delay_slower',
    );
  });
}
