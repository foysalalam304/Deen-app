import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens from the Figma/Design canvas.
class C {
  static const bg = Color(0xFFF1E8D9);
  static const brown = Color(0xFF4A2A1F);
  static const purple = Color(0xFF6B5799);
  static const yellow = Color(0xFFF9D200);
  static const orange = Color(0xFFFF8A33);
  static const muted = Color(0xFF6B4A3F);
  static const card = Color(0xFFFBF6EC);
}

/// Outfit for Latin, Noto Sans Bengali as fallback for Bangla.
TextStyle ts(double size, {FontWeight w = FontWeight.w600, Color c = C.brown, double? h}) =>
    GoogleFonts.outfit(fontSize: size, fontWeight: w, color: c, height: h)
        .copyWith(fontFamilyFallback: [GoogleFonts.notoSansBengali().fontFamily!]);

ThemeData appTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: C.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: C.purple, surface: C.bg),
    );
