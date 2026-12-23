import 'package:flutter/foundation.dart';

import 'focus_audio_engine.dart';
import 'focus_soundscape.dart';

/// App-level Focus Audio controller. Isolates Web Audio playback so Schedule
/// rebuilds stay cheap — UI listens via [Listenable].
class FocusAudioController extends ChangeNotifier {
  FocusAudioController();

  final FocusAudioEngine _engine = FocusAudioEngine();

  bool get isSupported => _engine.isSupported;
  bool get isPlaying => _engine.isPlaying;
  FocusSoundscape get soundscape => _engine.soundscape;
  double get volume => _engine.volume;

  Future<void> toggle() async {
    if (!isSupported) {
      notifyListeners();
      return;
    }
    if (isPlaying) {
      await _engine.pause();
    } else {
      await _engine.play(soundscape, volume: volume);
    }
    notifyListeners();
  }

  Future<void> play([FocusSoundscape? next]) async {
    if (!isSupported) return;
    await _engine.play(next ?? soundscape, volume: volume);
    notifyListeners();
  }

  Future<void> stop() async {
    await _engine.stop();
    notifyListeners();
  }

  Future<void> setSoundscape(FocusSoundscape next) async {
    await _engine.setSoundscape(next);
    notifyListeners();
  }

  Future<void> setVolume(double next) async {
    await _engine.setVolume(next);
    notifyListeners();
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }
}

/// Shared singleton for the Schedule chrome — avoids recreating AudioContext.
final FocusAudioController focusAudioController = FocusAudioController();
