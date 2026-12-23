import 'dart:ui';
import 'package:flutter/material.dart';

import 'ambient_glass_mood.dart';

/// Design tokens for Bubble's Apple Liquid Glass language.
/// Calm, tactile, ADHD-friendly — no purple glow defaults.
///
/// Accent / glass tint track [AmbientGlass.mood] so mood switches propagate
/// without rewriting every call site. Atmosphere blacks stay stable.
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
  static Color get accentMuted => AmbientGlass.mood.accent.withValues(alpha: 0.2);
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
  static const double radiusSm = 12;
  static const double radiusMd = 18;
  static const double radiusLg = 24;
  static const double radiusXl = 32;

  static const Duration springDuration = Duration(milliseconds: 480);
  static const Curve springCurve = Curves.easeOutCubic;

  /// Bouncy tactile spring for nav / check-off micro-interactions.
  static const Duration bounceDuration = Duration(milliseconds: 520);
  static const Curve bounceCurve = Curves.easeOutBack;

  static ImageFilter get blur =>
      ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma);

  static ImageFilter get blurStrong =>
      ImageFilter.blur(sigmaX: blurSigmaStrong, sigmaY: blurSigmaStrong);

  static LinearGradient glassGradient({Color? tint}) {
    final t = tint ?? AmbientGlass.mood.glassTint;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        t.withValues(alpha: 0.22),
        t.withValues(alpha: 0.06),
        Colors.white.withValues(alpha: 0.04),
      ],
      stops: const [0.0, 0.45, 1.0],
    );
  }

  static LinearGradient get specularEdge => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AmbientGlass.mood.specularHighlight.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.18],
      );

  static List<BoxShadow> ambientDepth({Color? glow}) => [
        BoxShadow(
          color: ambientShadow,
          blurRadius: 24,
          offset: const Offset(0, 10),
          spreadRadius: -4,
        ),
        if (glow != null)
          BoxShadow(
            color: glow.withValues(alpha: 0.18),
            blurRadius: 20,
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
}
