import 'package:flutter/material.dart';

/// The raw palette. This is the only file in the app that holds hex values.
///
/// Widgets never read these directly; they go through `Theme.of(context)`
/// (`context.colors`), so light and dark mode stay in one place.
/// The four brand colours come straight from the design brief; the neutrals
/// are tuned around them to keep the screen calm and low-contrast except
/// where we *want* attention (unread items, errors).
abstract final class AppPalette {
  // Brand (from the brief).
  static const Color cyan = Color(0xFF0891B2);
  static const Color cyanMist = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color coral = Color(0xFFE5484D);

  // Light neutrals.
  static const Color lightBackground = Color(0xFFF7FAFB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFE3EAEE);
  static const Color lightOutline = Color(0xFFD5E0E5);
  static const Color lightMuted = Color(0xFF5B7280);
  static const Color coralMist = Color(0xFFFCE8E8);

  // Dark neutrals. The cyan is lifted so it keeps ~4.5:1 on the dark surface.
  static const Color cyanBright = Color(0xFF3CC3E0);
  static const Color darkBackground = Color(0xFF0A1A22);
  static const Color darkSurface = Color(0xFF10242E);
  static const Color darkSurfaceHigh = Color(0xFF1B3542);
  static const Color darkOutline = Color(0xFF26434F);
  static const Color darkMuted = Color(0xFF93A9B3);
  static const Color darkCyanMist = Color(0xFF123B48);
  static const Color darkText = Color(0xFFE4EFF2);
  static const Color coralBright = Color(0xFFF07175);
  static const Color darkCoralMist = Color(0xFF3A1F23);
}
