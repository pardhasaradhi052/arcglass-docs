import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the Zero-Gravity Liquid Glass aesthetic with
/// understated Jarvis / Marvel & pop-culture micro-motif accents.
class LiquidGlassTheme {
  LiquidGlassTheme._();

  // Base Canvas & Glass Neutrals
  static const Color obsidianVoid = Color(0xFF070B12);
  static const Color deepSlate = Color(0xFF0D1420);
  static const Color glassFillDark = Color(0x52121A28);
  static const Color glassFillSatin = Color(0x6E162233);
  static const Color glassFillLight = Color(0x9EF5F8FC);
  static const Color paperSurface = Color(0xFFFCFDFF);
  static const Color paperInk = Color(0xFF141B26);
  static const Color paperSubtle = Color(0xFF566378);

  // Ambient Refraction & Highlight Rim
  static const Color arcCyan = Color(0xFF56D4FF);
  static const Color arcCyanSoft = Color(0x3856D4FF);
  static const Color highlightRim = Color(0x55FFFFFF);
  static const Color highlightRimSoft = Color(0x28D4ECFF);
  static const Color textPrimary = Color(0xFFF2F6FC);
  static const Color textSecondary = Color(0xFF9EB0C7);

  // Themed Tile Accents (Understated Satin Glare Tints)
  static const Color starkAmber = Color(0xFFF5A623);
  static const Color starkCrimson = Color(0xFFD93848);
  static const Color steelCyan = Color(0xFF3CC7E8);
  static const Color spideyCrimson = Color(0xFFE03A4E);
  static const Color lokiEmerald = Color(0xFF1CA86B);
  static const Color lokiGold = Color(0xFFD4AF37);
  static const Color omnitrixGreen = Color(0xFF00FF66);
  static const Color thorCobalt = Color(0xFF3B82F6);
  static const Color thorStorm = Color(0xFF60A5FA);
  static const Color pokeCrimson = Color(0xFFD64550);
  static const Color doomEmerald = Color(0xFF2D8A6B);
  static const Color doomSteel = Color(0xFF7B8E89);

  // Organic Curvature (Continuous Squircles / Pill Radii)
  static const double pillRadius = 40.0;
  static const double panelRadius = 32.0;
  static const double tileRadius = 22.0;

  static ThemeData buildTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    final interFamily = GoogleFonts.inter().fontFamily;

    return base.copyWith(
      scaffoldBackgroundColor: obsidianVoid,
      textTheme: base.textTheme.apply(
        fontFamily: interFamily,
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      colorScheme: const ColorScheme.dark(
        primary: arcCyan,
        secondary: lokiEmerald,
        surface: deepSlate,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }

  static TextStyle displayTitle({
    double size = 20,
    FontWeight weight = FontWeight.w600,
    Color color = textPrimary,
    double letterSpacing = -0.35,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle monoMeta({
    double size = 11.5,
    FontWeight weight = FontWeight.w500,
    Color color = textSecondary,
    double letterSpacing = 0.25,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}
