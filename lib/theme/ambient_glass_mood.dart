import 'package:flutter/material.dart';

/// Quick-switch Ambient Glass Moods — shift backdrop, accent, and specular tint.
enum AmbientGlassMoodId {
  calmTeal,
  midnightStudio,
  warmDawn,
  deepFocus,
}

extension AmbientGlassMoodIdX on AmbientGlassMoodId {
  String get storageId => name;

  static AmbientGlassMoodId fromStorage(String? id) {
    switch (id) {
      case 'midnightStudio':
        return AmbientGlassMoodId.midnightStudio;
      case 'warmDawn':
        return AmbientGlassMoodId.warmDawn;
      case 'deepFocus':
        return AmbientGlassMoodId.deepFocus;
      case 'calmTeal':
      default:
        return AmbientGlassMoodId.calmTeal;
    }
  }
}

class AmbientGlassMood {
  final AmbientGlassMoodId id;
  final String label;
  final String blurb;
  final Color accent;
  final Color accentDim;
  final Color backdropTop;
  final Color backdropMid;
  final Color backdropBottom;
  final Color glassTint;
  final Color specularHighlight;

  const AmbientGlassMood({
    required this.id,
    required this.label,
    required this.blurb,
    required this.accent,
    required this.accentDim,
    required this.backdropTop,
    required this.backdropMid,
    required this.backdropBottom,
    required this.glassTint,
    required this.specularHighlight,
  });

  static const calmTeal = AmbientGlassMood(
    id: AmbientGlassMoodId.calmTeal,
    label: 'Calm Teal',
    blurb: 'Soft cyan-steel focus',
    accent: Color(0xFF5EEAD4),
    accentDim: Color(0xFF2DD4BF),
    backdropTop: Color(0xFF141821),
    backdropMid: Color(0xFF0A0B0D),
    backdropBottom: Color(0xFF0D1218),
    glassTint: Color(0xFF8EC5FF),
    specularHighlight: Color(0x66FFFFFF),
  );

  static const midnightStudio = AmbientGlassMood(
    id: AmbientGlassMoodId.midnightStudio,
    label: 'Midnight Studio',
    blurb: 'Cool indigo night desk',
    accent: Color(0xFF7DD3FC),
    accentDim: Color(0xFF38BDF8),
    backdropTop: Color(0xFF101528),
    backdropMid: Color(0xFF07090F),
    backdropBottom: Color(0xFF0B1020),
    glassTint: Color(0xFF93C5FD),
    specularHighlight: Color(0x55B4C6FF),
  );

  static const warmDawn = AmbientGlassMood(
    id: AmbientGlassMoodId.warmDawn,
    label: 'Warm Dawn',
    blurb: 'Gentle amber morning light',
    accent: Color(0xFFF0B27A),
    accentDim: Color(0xFFE8A05A),
    backdropTop: Color(0xFF1C1512),
    backdropMid: Color(0xFF0E0B0A),
    backdropBottom: Color(0xFF16110E),
    glassTint: Color(0xFFFFD6A5),
    specularHighlight: Color(0x55FFE8CC),
  );

  static const deepFocus = AmbientGlassMood(
    id: AmbientGlassMoodId.deepFocus,
    label: 'Deep Focus',
    blurb: 'Muted forest concentration',
    accent: Color(0xFF6EE7B7),
    accentDim: Color(0xFF34D399),
    backdropTop: Color(0xFF0F1916),
    backdropMid: Color(0xFF070C0A),
    backdropBottom: Color(0xFF0C1411),
    glassTint: Color(0xFFA7F3D0),
    specularHighlight: Color(0x55CFFFEA),
  );

  static const List<AmbientGlassMood> all = [
    calmTeal,
    midnightStudio,
    warmDawn,
    deepFocus,
  ];

  static AmbientGlassMood byId(AmbientGlassMoodId id) {
    switch (id) {
      case AmbientGlassMoodId.midnightStudio:
        return midnightStudio;
      case AmbientGlassMoodId.warmDawn:
        return warmDawn;
      case AmbientGlassMoodId.deepFocus:
        return deepFocus;
      case AmbientGlassMoodId.calmTeal:
        return calmTeal;
    }
  }

  static AmbientGlassMood fromStorage(String? id) =>
      byId(AmbientGlassMoodIdX.fromStorage(id));
}

/// App-wide mood controller — keeps Liquid Glass tokens in sync without
/// forcing every call site to pass a BuildContext.
class AmbientGlass {
  AmbientGlass._();

  static final ValueNotifier<AmbientGlassMood> notifier =
      ValueNotifier<AmbientGlassMood>(AmbientGlassMood.calmTeal);

  static AmbientGlassMood get mood => notifier.value;

  static void apply(AmbientGlassMood next) {
    if (identical(notifier.value, next) || notifier.value.id == next.id) {
      return;
    }
    notifier.value = next;
  }

  static void applyId(String? storageId) {
    apply(AmbientGlassMood.fromStorage(storageId));
  }
}
