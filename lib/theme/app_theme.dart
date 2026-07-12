import 'package:flutter/material.dart';

/// Central palette for the app. Semantic + per-module accent colours.
class AppColors {
  AppColors._();

  // Brand
  static const primary = Color(0xFF12694A);
  static const primaryDark = Color(0xFF0C4A34);
  static const primaryContainer = Color(0xFFD6EFE2);
  static const onPrimaryContainer = Color(0xFF0A3F2C);

  // Neutrals
  static const bg = Color(0xFFF4F6F4);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF7F9F7);
  static const outline = Color(0xFFE4E8E4);
  static const outlineStrong = Color(0xFFD5DBD5);

  // Text
  static const ink = Color(0xFF161B18);
  static const muted = Color(0xFF5E665F);
  static const faint = Color(0xFF98A09A);

  // Money semantics
  static const revenue = Color(0xFF12805A);
  static const expense = Color(0xFFBE4A2F);
  static const warning = Color(0xFFB7791F);

  // Module accents
  static const trips = Color(0xFF12805A);
  static const borrowTxn = Color(0xFF6D4AC2);
  static const diesel = Color(0xFFC2761B);
  static const reports = Color(0xFF2563EB);
  static const vendors = Color(0xFF0E8C7A);
  static const borrowVendors = Color(0xFF7C3AED);
  static const trucks = Color(0xFF48586B);
}

/// Shared decoration tokens.
class AppDecor {
  AppDecor._();

  static const double radius = 16;
  static const double radiusSm = 12;

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0D141A16), blurRadius: 14, offset: Offset(0, 4)),
  ];

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF12694A), Color(0xFF17845E)],
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.expense,
      outline: AppColors.outline,
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDecor.radiusSm),
          borderSide: BorderSide(color: c, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: _textTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: Colors.black12,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: AppColors.ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: const TextStyle(color: AppColors.faint),
        floatingLabelStyle:
            const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
        labelStyle: const TextStyle(color: AppColors.muted),
        enabledBorder: border(AppColors.outlineStrong),
        border: border(AppColors.outlineStrong),
        focusedBorder: border(AppColors.primary, 1.6),
        errorBorder: border(AppColors.expense),
        focusedErrorBorder: border(AppColors.expense, 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDecor.radiusSm)),
          textStyle: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.1),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.outlineStrong),
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDecor.radiusSm)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        highlightElevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: const DividerThemeData(
          color: AppColors.outline, thickness: 1, space: 24),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.muted,
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
      iconTheme: const IconThemeData(color: AppColors.muted),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.primary),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(color: Colors.white),
        insetPadding: EdgeInsets.all(16),
      ),
    );
  }

  static TextTheme _textTheme() {
    const ink = AppColors.ink;
    const muted = AppColors.muted;
    return const TextTheme(
      headlineSmall:
          TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5),
      titleLarge:
          TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.3),
      titleMedium:
          TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.1),
      titleSmall: TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(color: ink, fontSize: 15, height: 1.35),
      bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.35),
      bodySmall: TextStyle(color: muted, fontSize: 12.5, height: 1.3),
      labelLarge: TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(
          color: muted, fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: 0.6),
    );
  }
}
