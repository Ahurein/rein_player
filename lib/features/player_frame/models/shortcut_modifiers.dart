import 'package:flutter/services.dart';

/// Modifiers that can be required by a keyboard shortcut.
enum ShortcutModifier { shift, control, alt }

/// Unicode code points produced by pressing Shift together with a punctuation
/// key on common layouts, mapped to the unshifted key. They are normalised so
/// a shortcut bound to `,` can also be triggered as `Shift + ,` (which
/// reports `<`).
const Map<int, int> _shiftedKeyCodes = {
  0x3c: 0x2c, // < -> ,
  0x3e: 0x2e, // > -> .
  0x3f: 0x2f, // ? -> /
  0x3a: 0x3b, // : -> ;
  0x22: 0x27, // " -> '
  0x7b: 0x5b, // { -> [
  0x7d: 0x5d, // } -> ]
  0x7c: 0x5c, // | -> \
  0x2b: 0x3d, // + -> =
  0x5f: 0x2d, // _ -> -
  0x7e: 0x60, // ~ -> `
};

/// Normalises a logical key so shifted punctuation matches its base key.
LogicalKeyboardKey normalizeShortcutKey(LogicalKeyboardKey key) {
  final unshifted = _shiftedKeyCodes[key.keyId];
  if (unshifted == null) return key;
  return LogicalKeyboardKey.findKeyByKeyId(unshifted) ?? key;
}

/// The modifiers currently held down.
Set<ShortcutModifier> activeShortcutModifiers() {
  final keyboard = HardwareKeyboard.instance;
  return {
    if (keyboard.isShiftPressed) ShortcutModifier.shift,
    if (keyboard.isControlPressed) ShortcutModifier.control,
    if (keyboard.isAltPressed) ShortcutModifier.alt,
  };
}

/// Returns true when the pressed key + modifier combination satisfies the
/// shortcut binding. Modifiers must match exactly so that `,` and
/// `Shift + ,` can be bound to different actions.
bool shortcutMatches({
  required LogicalKeyboardKey bindingKey,
  required Set<ShortcutModifier> bindingModifiers,
  required LogicalKeyboardKey pressedKey,
  required Set<ShortcutModifier> pressedModifiers,
}) {
  if (normalizeShortcutKey(bindingKey) != normalizeShortcutKey(pressedKey)) {
    return false;
  }
  if (bindingModifiers.length != pressedModifiers.length) return false;
  return bindingModifiers.containsAll(pressedModifiers);
}

/// Human readable modifier prefix, e.g. `Ctrl + Shift`.
String modifierDisplayName(Set<ShortcutModifier> modifiers) {
  if (modifiers.isEmpty) return '';
  const order = [
    ShortcutModifier.control,
    ShortcutModifier.alt,
    ShortcutModifier.shift,
  ];
  const labels = {
    ShortcutModifier.control: 'Ctrl',
    ShortcutModifier.alt: 'Alt',
    ShortcutModifier.shift: 'Shift',
  };
  return order
      .where(modifiers.contains)
      .map((modifier) => labels[modifier]!)
      .join(' + ');
}
