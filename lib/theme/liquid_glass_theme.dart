import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the Icy Frosted "Zero-Gravity Liquid Glass" aesthetic
/// modeled on the reference screenshots, with understated Jarvis / Marvel &
/// pop-culture circular micro-badges.
class LiquidGlassTheme {
  LiquidGlassTheme._();

  // Light Icy Frosted Canvas & Paper
  static const Color iceCanvas = Color(0xFFE2EBF2);
  static const Color iceCanvasSoft = Color(0xFFEDF3F8);
  static const Color paperSurface = Color(0xFFFFFFFF);
  static const Color pageDivider = Color(0xFFD0DAE4);

  // Frosted Glass Surfaces
  static const Color glassFill = Color(0xCCF2F7FB);
  static const Color glassFillStrong = Color(0xE0F5F9FC);
  static const Color glassTile = Color(0xD8F4F8FC);
  static const Color glassSubtle = Color(0x99FFFFFF);

  // Highlight Rims & Shadows
  static const Color highlightRim = Color(0xE6FFFFFF);
  static const Color highlightRimSoft = Color(0xB3DCE7F0);
  static const Color shadowTint = Color(0x1C142840);
  static const Color shadowDeep = Color(0x28102238);

  // Typography Colors
  static const Color textPrimary = Color(0xFF141D28);
  static const Color textSecondary = Color(0xFF536578);
  static const Color textMuted = Color(0xFF7B8C9E);

  // Selection & Ambient Accents
  static const Color arcCyan = Color(0xFF38B6E8);
  static const Color arcCyanGlow = Color(0xFF7CD8F7);
  static const Color activePillFill = Color(0x8CC4E5F8);
  static const Color activePillBorder = Color(0xFF91CBE8);
  static const Color selectionBlue = Color(0x4238BDF8);
  static const Color selectionHandle = Color(0xFF2EA3DC);

  // Pop-Culture Circular Micro-Badge Accents
  static const Color starkAmber = Color(0xFFF5A623);
  static const Color steelCyan = Color(0xFF2F80A6);
  static const Color spideyCrimson = Color(0xFFD92B3A);
  static const Color lokiEmerald = Color(0xFF188E5B);
  static const Color lokiGold = Color(0xFFD4AF37);
  static const Color omnitrixGreen = Color(0xFF4BE32A);
  static const Color thorSlate = Color(0xFF4A5A70);
  static const Color thorStorm = Color(0xFF3B82F6);
  static const Color pokeCrimson = Color(0xFFD93848);
  static const Color doomEmerald = Color(0xFF1D6B4F);
  static const Color doomSteel = Color(0xFF6B7C78);

  // Organic Curvature
  static const double pillRadius = 40.0;
  static const double panelRadius = 32.0;
  static const double tileRadius = 18.0;

  static ThemeData buildTheme() {
    final base = ThemeData.light(useMaterial3: true);
    final interFamily = GoogleFonts.inter().fontFamily;

    return base.copyWith(
      scaffoldBackgroundColor: iceCanvas,
      textTheme: base.textTheme.apply(
        fontFamily: interFamily,
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      colorScheme: const ColorScheme.light(
        primary: arcCyan,
        secondary: lokiEmerald,
        surface: paperSurface,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }

  static TextStyle displayTitle({
    double size = 18,
    FontWeight weight = FontWeight.w700,
    Color color = textPrimary,
    double letterSpacing = -0.3,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle paperHeading({
    double size = 18,
    FontWeight weight = FontWeight.w700,
    Color color = const Color(0xFF14181F),
  }) {
    return GoogleFonts.sourceSerif4(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.28,
    );
  }

  static TextStyle paperBody({
    double size = 12.2,
    Color color = const Color(0xFF202630),
  }) {
    return GoogleFonts.sourceSerif4(
      fontSize: size,
      color: color,
      height: 1.48,
    );
  }

  static TextStyle metaText({
    double size = 11.5,
    FontWeight weight = FontWeight.w500,
    Color color = textSecondary,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }
}
