import 'package:flutter/foundation.dart';

/// Whether to show keyboard shortcut hints (desktop and web).
bool get prefersKeyboardHints {
  if (kIsWeb) return true;
  return switch (defaultTargetPlatform) {
    TargetPlatform.windows ||
    TargetPlatform.macOS ||
    TargetPlatform.linux =>
      true,
    _ => false,
  };
}

/// Fires a haptic, ignoring platforms that don't support it.
void playHaptic(Future<void> Function() haptic) {
  haptic().catchError((Object _) {});
}
