import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/player_frame/models/shortcut_modifiers.dart';

void main() {
  group('shortcutMatches', () {
    test('matches the same key without modifiers', () {
      expect(
        shortcutMatches(
          bindingKey: LogicalKeyboardKey.keyW,
          bindingModifiers: const {},
          pressedKey: LogicalKeyboardKey.keyW,
          pressedModifiers: const {},
        ),
        isTrue,
      );
    });

    test('requires modifiers to match exactly', () {
      expect(
        shortcutMatches(
          bindingKey: LogicalKeyboardKey.comma,
          bindingModifiers: const {ShortcutModifier.shift},
          pressedKey: LogicalKeyboardKey.comma,
          pressedModifiers: const {},
        ),
        isFalse,
      );

      expect(
        shortcutMatches(
          bindingKey: LogicalKeyboardKey.comma,
          bindingModifiers: const {ShortcutModifier.shift},
          pressedKey: LogicalKeyboardKey.comma,
          pressedModifiers: const {ShortcutModifier.shift},
        ),
        isTrue,
      );
    });

    test('distinguishes plain and Ctrl punctuation shortcuts', () {
      expect(
        shortcutMatches(
          bindingKey: LogicalKeyboardKey.period,
          bindingModifiers: const {},
          pressedKey: LogicalKeyboardKey.period,
          pressedModifiers: const {ShortcutModifier.control},
        ),
        isFalse,
      );
    });

    test('shifted punctuation is normalised to its base key', () {
      // Pressing Shift+, reports `<` on common layouts.
      expect(
        shortcutMatches(
          bindingKey: LogicalKeyboardKey.comma,
          bindingModifiers: const {ShortcutModifier.shift},
          pressedKey: LogicalKeyboardKey.findKeyByKeyId(0x3c)!,
          pressedModifiers: const {ShortcutModifier.shift},
        ),
        isTrue,
      );

      expect(normalizeShortcutKey(LogicalKeyboardKey.question),
          LogicalKeyboardKey.slash);
    });
  });

  group('modifierDisplayName', () {
    test('renders combinations in a stable order', () {
      expect(modifierDisplayName(const {}), '');
      expect(modifierDisplayName(const {ShortcutModifier.alt}), 'Alt');
      expect(
        modifierDisplayName(
          const {ShortcutModifier.shift, ShortcutModifier.control},
        ),
        'Ctrl + Shift',
      );
    });
  });
}
