/// Built-in lightweight focus soundscapes (synthesized — no audio assets).
enum FocusSoundscape {
  brownNoise,
  warmKeys,
  softPulse,
}

extension FocusSoundscapeX on FocusSoundscape {
  String get label {
    switch (this) {
      case FocusSoundscape.brownNoise:
        return 'Brown Noise';
      case FocusSoundscape.warmKeys:
        return 'Warm Keys';
      case FocusSoundscape.softPulse:
        return 'Soft Pulse';
    }
  }

  String get shortLabel {
    switch (this) {
      case FocusSoundscape.brownNoise:
        return 'Brown';
      case FocusSoundscape.warmKeys:
        return 'Keys';
      case FocusSoundscape.softPulse:
        return 'Pulse';
    }
  }

  /// Hint for the glass waveform visualizer energy profile.
  double get visualEnergy {
    switch (this) {
      case FocusSoundscape.brownNoise:
        return 0.55;
      case FocusSoundscape.warmKeys:
        return 0.35;
      case FocusSoundscape.softPulse:
        return 0.7;
    }
  }
}
