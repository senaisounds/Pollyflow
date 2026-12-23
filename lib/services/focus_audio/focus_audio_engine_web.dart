import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart' as web;

import 'focus_soundscape.dart';

/// Web Audio API engine via package:web — zero audio assets.
class FocusAudioEngine {
  web.AudioContext? _ctx;
  web.GainNode? _master;
  final List<web.AudioNode> _nodes = <web.AudioNode>[];
  final List<web.AudioBufferSourceNode> _sources =
      <web.AudioBufferSourceNode>[];
  Timer? _pulseTimer;

  bool _playing = false;
  FocusSoundscape _soundscape = FocusSoundscape.brownNoise;
  double _volume = 0.35;

  bool get isSupported => true;
  bool get isPlaying => _playing;
  FocusSoundscape get soundscape => _soundscape;
  double get volume => _volume;

  Future<web.AudioContext> _ensureCtx() async {
    final existing = _ctx;
    if (existing != null) {
      if (existing.state == 'suspended') {
        try {
          await existing.resume().toDart;
        } catch (_) {}
      }
      return existing;
    }
    final ctx = web.AudioContext();
    _ctx = ctx;
    final master = ctx.createGain();
    master.gain.value = _volume;
    master.connect(ctx.destination);
    _master = master;
    if (ctx.state == 'suspended') {
      try {
        await ctx.resume().toDart;
      } catch (_) {}
    }
    return ctx;
  }

  Future<void> play(FocusSoundscape soundscape, {double volume = 0.35}) async {
    _volume = volume.clamp(0.0, 1.0);
    _soundscape = soundscape;
    await stop();
    final ctx = await _ensureCtx();
    _master?.gain.value = _volume;
    _playing = true;
    switch (soundscape) {
      case FocusSoundscape.brownNoise:
        await _startBrownNoise(ctx);
      case FocusSoundscape.warmKeys:
        _startWarmKeys(ctx);
      case FocusSoundscape.softPulse:
        _startSoftPulse(ctx);
    }
  }

  Future<void> pause() async => stop();

  Future<void> stop() async {
    _pulseTimer?.cancel();
    _pulseTimer = null;
    for (final s in List<web.AudioBufferSourceNode>.from(_sources)) {
      try {
        s.stop();
      } catch (_) {}
      try {
        s.disconnect();
      } catch (_) {}
    }
    _sources.clear();
    for (final n in List<web.AudioNode>.from(_nodes)) {
      try {
        n.disconnect();
      } catch (_) {}
    }
    _nodes.clear();
    _playing = false;
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    _master?.gain.value = _volume;
  }

  Future<void> setSoundscape(FocusSoundscape soundscape) async {
    if (!_playing) {
      _soundscape = soundscape;
      return;
    }
    await play(soundscape, volume: _volume);
  }

  Future<void> _startBrownNoise(web.AudioContext ctx) async {
    const seconds = 2;
    final rate = ctx.sampleRate.round();
    final frames = rate * seconds;
    final buffer = ctx.createBuffer(1, frames, rate.toDouble());
    // JSFloat32Array.toDart is a live view into the AudioBuffer channel.
    final channel = buffer.getChannelData(0).toDart;
    var last = 0.0;
    final rnd = math.Random(7);
    for (var i = 0; i < frames; i++) {
      final white = rnd.nextDouble() * 2 - 1;
      last = (last + 0.02 * white) / 1.02;
      channel[i] = (last * 3.5).clamp(-1.0, 1.0);
    }

    final filter = ctx.createBiquadFilter();
    filter.type = 'lowpass';
    filter.frequency.value = 320;
    filter.Q.value = 0.7;
    filter.connect(_master!);
    _nodes.add(filter);

    final src = ctx.createBufferSource();
    src.buffer = buffer;
    src.loop = true;
    src.connect(filter);
    src.start();
    _sources.add(src);
  }

  void _startWarmKeys(web.AudioContext ctx) {
    const freqs = <double>[130.81, 164.81, 196.00];
    final lfo = ctx.createOscillator();
    lfo.type = 'sine';
    lfo.frequency.value = 0.08;
    final lfoGain = ctx.createGain();
    lfoGain.gain.value = 0.1;
    lfo.connect(lfoGain);
    lfo.start();
    _nodes.addAll([lfo, lfoGain]);

    for (final f in freqs) {
      final osc = ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.value = f;
      final gain = ctx.createGain();
      gain.gain.value = 0.11;
      lfoGain.connect(gain.gain);
      osc.connect(gain);
      gain.connect(_master!);
      osc.start();
      _nodes.addAll([osc, gain]);
    }
  }

  void _startSoftPulse(web.AudioContext ctx) {
    void beat() {
      if (!_playing) return;
      final now = ctx.currentTime;
      final osc = ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.value = 62;
      final gain = ctx.createGain();
      gain.gain.value = 0.0001;
      osc.connect(gain);
      gain.connect(_master!);
      gain.gain
        ..setValueAtTime(0.0001, now)
        ..exponentialRampToValueAtTime(0.2, now + 0.05)
        ..exponentialRampToValueAtTime(0.0001, now + 0.55);
      osc.start(now);
      osc.stop(now + 0.6);
      _nodes.addAll([osc, gain]);
    }

    beat();
    _pulseTimer = Timer.periodic(const Duration(milliseconds: 920), (_) {
      beat();
    });
  }

  void dispose() {
    unawaited(stop());
    final ctx = _ctx;
    if (ctx != null) {
      unawaited(() async {
        try {
          await ctx.close().toDart;
        } catch (_) {}
      }());
    }
    _ctx = null;
    _master = null;
  }
}
