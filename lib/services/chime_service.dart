import 'package:flutter/foundation.dart';

import 'focus_audio/focus_audio_engine.dart';
import 'focus_audio/focus_soundscape.dart';

/// Soft synthesized check-off chime. Off / gentle by default; Web-only.
///
/// Uses a short one-shot Soft Pulse envelope so we never ship audio assets
/// and native / test builds stay no-op.
class ChimeService {
  ChimeService._();

  static final FocusAudioEngine _engine = FocusAudioEngine();
  static bool _busy = false;

  /// Play a gentle completion blip when [enabled] is true.
  static Future<void> playCheckOff({required bool enabled}) async {
    if (!enabled || !kIsWeb || !_engine.isSupported || _busy) return;
    _busy = true;
    try {
      // Soft Pulse at low volume — never jarring.
      await _engine.play(FocusSoundscape.softPulse, volume: 0.18);
      await Future<void>.delayed(const Duration(milliseconds: 380));
      await _engine.stop();
    } catch (_) {
      // Audio may be blocked until a gesture; fail quietly.
    } finally {
      _busy = false;
    }
  }
}
