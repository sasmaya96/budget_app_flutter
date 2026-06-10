// ============================================================
// FILE: app_theme.dart
// BERISI: WARNA DAN TEMA APLIKASI
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================
// APPCOLORS - SEMUA WARNA YANG DIGUNAKAN APLIKASI
// ============================================================
class AppColors {
  // BRAND COLORS (WARNA UTAMA)
  static const butter = Color(0xFFFFEDAB);      // Kuning krem (untuk teks)
  static const butterDark = Color(0xFFCCA800);  // Kuning tua
  static const cherry = Color(0xFF75070C);      // Merah (untuk pengeluaran)
  static const cherryDark = Color(0xFF5A0509);  // Merah tua
  static const olive = Color(0xFF4F6815);       // Hijau (untuk pemasukan)
  static const oliveLight = Color(0xFF6B8A1F);  // Hijau muda

  // NEUTRAL COLORS (WARNA NETRAL)
  static const oat = Color(0xFFFBF8F3);         // Beige (background)
  static const oatDark = Color(0xFFE8E0D5);     // Beige tua
  static const white = Color(0xFFFFFFFF);       // Putih
  static const black = Color(0xFF1A1A1A);       // Hitam
  static const grey = Color(0xFF757575);        // Abu-abu
  static const greyLight = Color(0xFFE0E0E0);   // Abu-abu muda

  // STATUS COLORS (WARNA STATUS)
  static const success = Color(0xFF2E7D32);     // Hijau sukses
  static const error = Color(0xFFC62828);       // Merah error
}

// ============================================================
// APPTHEME - TEMA KUSTOM UNTUK SELURUH APLIKASI
// ============================================================
class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,  // Menggunakan Material Design 3
      scaffoldBackgroundColor: AppColors.oat,  // Background utama

      // SKEMA WARNA
      colorScheme: const ColorScheme.light(
        primary: AppColors.cherry,      // Warna utama (merah)
        onPrimary: AppColors.butter,    // Warna teks di atas primary
        secondary: AppColors.olive,     // Warna sekunder (hijau)
        onSecondary: AppColors.butter,  // Warna teks di atas secondary
        surface: AppColors.white,       // Warna surface (card, sheet)
        onSurface: AppColors.black,     // Warna teks di surface
        error: AppColors.error,         // Warna error
      ),

      // ========================================================
      // APPBAR THEME
      // ========================================================
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cherry,
        foregroundColor: AppColors.butter,
        elevation: 0,  // Tanpa shadow
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,  // Status bar icon putih
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: AppColors.butter,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: AppColors.butter, size: 24),
      ),

      // ========================================================
      // CARD THEME
      // ========================================================
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.oatDark, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // ========================================================
      // BUTTON THEMES
      // ========================================================
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.cherry,
          foregroundColor: AppColors.butter,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.cherry,
          side: const BorderSide(color: AppColors.cherry, width: 1.5),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),

      // ========================================================
      // FAB THEME (FLOATING ACTION BUTTON)
      // ========================================================
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.cherry,
        foregroundColor: AppColors.butter,
        elevation: 4,
        highlightElevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),

      // ========================================================
      // INPUT DECORATION (TEXT FIELD)
      // ========================================================
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.oatDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.oatDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.cherry, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        labelStyle: const TextStyle(color: AppColors.grey, fontWeight: FontWeight.w500),
        hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
      ),

      // ========================================================
      // CHIP THEME
      // ========================================================
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.oat,
        selectedColor: AppColors.cherry,
        labelStyle: const TextStyle(
          color: AppColors.cherry,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        secondaryLabelStyle: const TextStyle(color: AppColors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: AppColors.oatDark),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),

      // ========================================================
      // BOTTOM NAVIGATION BAR THEME
      // ========================================================
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.cherry,
        unselectedItemColor: AppColors.grey,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),

      // ========================================================
      // TEXT THEME
      // ========================================================
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: AppColors.black,
          letterSpacing: -1,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppColors.black,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.black,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: AppColors.black),
        bodyMedium: TextStyle(fontSize: 14, color: AppColors.black),
        bodySmall: TextStyle(fontSize: 12, color: AppColors.grey),
      ),

      // ========================================================
      // DIVIDER THEME
      // ========================================================
      dividerTheme: const DividerThemeData(
        color: AppColors.oatDark,
        thickness: 1,
        space: 1,
      ),
    );
  }
}