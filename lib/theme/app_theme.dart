import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// GoofyTails Design System
/// All colors, fonts, and styles for the entire app.
/// Change values here → entire app updates instantly.
class AppTheme {
  // ============================================
  // 🎨 COLORS — Brand identity
  // ============================================

  /// Primary coral — exact match to goofytails.com (#f15f4e)
  static const Color primaryCoral = Color(0xFFF15F4E);

  /// Secondary teal — used for footer-style accents, badges
  static const Color secondaryTeal = Color(0xFF1F7D7D);

  /// Light coral background — for product cards, soft accent areas
  static const Color lightCoral = Color(0xFFFCE4DE);

  /// Pure white — main backgrounds
  static const Color white = Color(0xFFFFFFFF);

  /// Dark text — headings and primary text
  static const Color darkText = Color(0xFF1A1A1A);

  /// Body text — descriptions and secondary text
  static const Color bodyText = Color(0xFF666666);

  /// Light grey — borders, dividers, disabled states
  static const Color lightGrey = Color(0xFFEEEEEE);

  /// Background grey — empty states
  static const Color backgroundGrey = Color(0xFFF5F5F5);

  /// Error/danger red — used for delete, errors
  static const Color errorRed = Color(0xFFE53935);

  /// Success green — for confirmations
  static const Color successGreen = Color(0xFF43A047);

  // ============================================
  // 🔤 FONTS — Inter + Noto Sans
  // Noto Sans used for body because it supports ₹ symbol
  // ============================================

  static TextStyle get heading => GoogleFonts.inter(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: darkText,
    letterSpacing: 0.5,
  );

  static TextStyle get subHeading => GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: darkText,
    letterSpacing: 1.6,
  );

  static TextStyle get body =>
      GoogleFonts.notoSans(fontSize: 14, color: bodyText);

  static TextStyle get bodyBold => GoogleFonts.notoSans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: darkText,
  );

  static TextStyle get caption =>
      GoogleFonts.notoSans(fontSize: 12, color: bodyText);

  static TextStyle get buttonText => GoogleFonts.notoSans(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: white,
  );

  // ============================================
  // 🐾 REUSABLE WIDGETS — Same across all screens
  // ============================================

  /// Logo — always height 60, same on every screen
  static Widget get logo =>
      Image.asset('assets/images/goofytails_logo.png', height: 60);

  /// Screen header — logo + heading + subtitle, identical on every screen
  static Widget screenHeader({
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [logo, if (trailing != null) trailing],
        ),
        const SizedBox(height: 24),
        Text(title, style: heading),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle, style: body),
        ],
      ],
    );
  }

  // ============================================
  // 📦 STYLES — Reusable components
  // ============================================

  static BoxDecoration get cardDecoration => BoxDecoration(
    color: white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: lightGrey),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  static ButtonStyle get primaryButton => ElevatedButton.styleFrom(
    backgroundColor: primaryCoral,
    foregroundColor: white,
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 0,
  );

  // ============================================
  // 🎭 MAIN THEME — applied globally in main.dart
  // ============================================

  static ThemeData get lightTheme => ThemeData(
    primaryColor: primaryCoral,
    scaffoldBackgroundColor: white,
    fontFamily: GoogleFonts.notoSans().fontFamily,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryCoral,
      primary: primaryCoral,
      secondary: secondaryTeal,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButton),
    appBarTheme: AppBarTheme(
      backgroundColor: white,
      foregroundColor: darkText,
      elevation: 0,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: darkText,
        letterSpacing: 1.6,
      ),
    ),
  );
}
