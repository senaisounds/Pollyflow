import 'dart:ui';
import 'package:flutter/material.dart';

import 'ambient_glass_mood.dart';

/// Design tokens for Bubble's Apple Liquid Glass language.
/// Optical lens refraction, spring physics, calm ADHD-friendly hierarchy.
class LiquidGlassTokens {
  LiquidGlassTokens._();

  // Atmosphere
  static const Color voidBlack = Color(0xFF0A0B0D);
  static const Color deepSlate = Color(0xFF12141A);
  static const Color mist = Color(0xFF1A1D26);
  static const Color glassFill = Color(0x33FFFFFF);
  static const Color glassFillStrong = Color(0x40FFFFFF);
  static const Color glassBorder = Color(0x55FFFFFF);
  static const Color glassBorderSoft = Color(0x28FFFFFF);
  static const Color specular = Color(0x66FFFFFF);
  static const Color ambientShadow = Color(0x66000000);

  // Accents — resolve from Ambient Glass Mood (Calm Teal default)
  static Color get accent => AmbientGlass.mood.accent;
  static Color get accentDim => AmbientGlass.mood.accentDim;
  static Color get accentMuted =>
      AmbientGlass.mood.accent.withValues(alpha: 0.2);
  static Color get glassTint => AmbientGlass.mood.glassTint;
  static Color get specularMood => AmbientGlass.mood.specularHighlight;

  static const Color nowLine = Color(0xFFFF3B4A);
  static const Color nowGlow = Color(0x66FF3B4A);
  static const Color carriedPill = Color(0xFF94A3B8);
  static const Color freeBlock = Color(0xFF64748B);
  static const Color microBlock = Color(0xFFFBBF24);
  static const Color deepWork = Color(0xFF38BDF8);
  static const Color creative = Color(0xFFA78BFA);
  static const Color health = Color(0xFF4ADE80);
  static const Color concept = Color(0xFFF472B6);

  static const double blurSigma = 18;
  static const double blurSigmaStrong = 28;

  // Continuous / pill radii (use with [continuousShape] for Apple squircle)
  static const double radiusSm = 14;
  static const double radiusMd = 22;
  static const double radiusLg = 30;
  static const double radiusXl = 40;
  static const double radiusPill = 999;

  static const Duration springDuration = Duration(milliseconds: 480);
  static const Curve springCurve = Curves.easeOutCubic;
  static const Duration bounceDuration = Duration(milliseconds: 520);
  static const Curve bounceCurve = Curves.easeOutBack;
  /// Traveling lens / pill indicator spring (GlassTabs / GlassTabBar feel).
  static const Duration lensTravelDuration = Duration(milliseconds: 560);
  static const Curve lensTravelCurve = Curves.easeOutBack;

  static ImageFilter get blur =>
      ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma);

  static ImageFilter get blurStrong =>
      ImageFilter.blur(sigmaX: blurSigmaStrong, sigmaY: blurSigmaStrong);

  /// Superellipse-ish continuous corner shape (iOS continuous corners).
  static ContinuousRectangleBorder continuousShape({
    double radius = radiusMd,
    BorderSide side = BorderSide.none,
  }) {
    return ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: side,
    );
  }

  static BorderRadius continuousRadius([double radius = radiusMd]) =>
      BorderRadius.circular(radius);

  /// Inner lens depth — darker lower-right, brighter upper-left.
  static LinearGradient glassGradient({Color? tint}) {
    final t = tint ?? AmbientGlass.mood.glassTint;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        t.withValues(alpha: 0.28),
        t.withValues(alpha: 0.10),
        Colors.white.withValues(alpha: 0.04),
        Colors.black.withValues(alpha: 0.12),
      ],
      stops: const [0.0, 0.35, 0.72, 1.0],
    );
  }

  /// Crisp directional specular rim (top-left highlight).
  static LinearGradient get specularEdge => LinearGradient(
        begin: const Alignment(-0.9, -1.0),
        end: const Alignment(0.35, 0.55),
        colors: [
          AmbientGlass.mood.specularHighlight.withValues(alpha: 0.72),
          Colors.white.withValues(alpha: 0.22),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.18, 0.42],
      );

  /// Subtle chromatic / prismatic edge sheen along the rim.
  static LinearGradient chromaticEdge({Color? tint}) {
    final t = tint ?? AmbientGlass.mood.accent;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        const Color(0x88A5F3FC),
        t.withValues(alpha: 0.45),
        const Color(0x66FBCFE8),
        Colors.white.withValues(alpha: 0.18),
      ],
      stops: const [0.0, 0.35, 0.7, 1.0],
    );
  }

  /// Soft under-glow ambient depth.
  static List<BoxShadow> ambientDepth({Color? glow}) => [
        BoxShadow(
          color: ambientShadow,
          blurRadius: 28,
          offset: const Offset(0, 12),
          spreadRadius: -6,
        ),
        if (glow != null)
          BoxShadow(
            color: glow.withValues(alpha: 0.2),
            blurRadius: 22,
            spreadRadius: -2,
          ),
      ];

  /// Elevated peel shadow while dragging Hour Boxes.
  static List<BoxShadow> peelShadow({Color? glow}) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.55),
          blurRadius: 28,
          offset: const Offset(0, 18),
          spreadRadius: -6,
        ),
        BoxShadow(
          color: (glow ?? accent).withValues(alpha: 0.22),
          blurRadius: 22,
          offset: const Offset(0, 8),
          spreadRadius: -2,
        ),
      ];

  static LinearGradient moodBackdrop([AmbientGlassMood? mood]) {
    final m = mood ?? AmbientGlass.mood;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [m.backdropTop, m.backdropMid, m.backdropBottom],
    );
  }

  // —— Typography ——
  static const FontFeature tabular = FontFeature.tabularFigures();

  static TextStyle display({Color? color, double size = 28}) => TextStyle(
        color: color ?? Colors.white,
        fontSize: size,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.15,
      );

  static TextStyle title({Color? color, double size = 17}) => TextStyle(
        color: color ?? Colors.white,
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.25,
      );

  static TextStyle body({Color? color, double size = 14}) => TextStyle(
        color: color ?? Colors.white.withValues(alpha: 0.78),
        fontSize: size,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.35,
      );

  static TextStyle caption({Color? color, double size = 12}) => TextStyle(
        color: color ?? Colors.white.withValues(alpha: 0.5),
        fontSize: size,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        height: 1.3,
      );

  /// Clocks, timers, durations — always tabular figures.
  static TextStyle monoTime({Color? color, double size = 13}) => TextStyle(
        color: color ?? Colors.white,
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        fontFeatures: const [tabular],
        height: 1.2,
      );

  static EdgeInsets pagePadding = const EdgeInsets.fromLTRB(20, 12, 20, 20);
  static EdgeInsets sectionGap = const EdgeInsets.only(bottom: 20);
}
