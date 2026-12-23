import 'focus_soundscape.dart';

/// Non-web fallback — compiles cleanly on native / tests, no-ops at runtime.
class FocusAudioEngine {
  bool get isSupported => false;
  bool get isPlaying => false;
  FocusSoundscape get soundscape => FocusSoundscape.brownNoise;
  double get volume => 0.35;

  Future<void> play(FocusSoundscape soundscape, {double volume = 0.35}) async {}

  Future<void> pause() async {}

  Future<void> stop() async {}

  Future<void> setVolume(double volume) async {}

  Future<void> setSoundscape(FocusSoundscape soundscape) async {}

  void dispose() {}
}
