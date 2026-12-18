import 'package:flutter/material.dart';

/// Brand palette from the PRD.
class AppColors {
  AppColors._();

  static const softPink = Color(0xFFF6EAF0);
  static const lavender = Color(0xFFDCCDEB);
  static const mutedPurple = Color(0xFFA995C5);
  static const warmCream = Color(0xFFFFF9F6);
  static const dustyRose = Color(0xFFE8DDE5);
  static const deepPlum = Color(0xFF554A60);

  // Dark-mode companions derived from Deep Plum.
  static const plumNight = Color(0xFF221D27);
  static const plumSurface = Color(0xFF2E2734);
  static const plumRaised = Color(0xFF3B3343);

  static const star = Color(0xFFE9B949);

  /// Soft gradients used for image placeholders, picked by a stable seed.
  static const placeholderGradients = <List<Color>>[
    [lavender, mutedPurple],
    [softPink, dustyRose],
    [dustyRose, mutedPurple],
    [warmCream, lavender],
    [lavender, softPink],
    [mutedPurple, deepPlum],
  ];
}

class AppRadius {
  AppRadius._();
  static const sm = 12.0;
  static const md = 18.0;
  static const lg = 24.0;
  static const pill = 100.0;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.mutedPurple,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.deepPlum,
      onPrimary: Colors.white,
      primaryContainer: AppColors.lavender,
      onPrimaryContainer: AppColors.deepPlum,
      secondary: AppColors.mutedPurple,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.softPink,
      onSecondaryContainer: AppColors.deepPlum,
      tertiary: AppColors.dustyRose,
      surface: AppColors.warmCream,
      onSurface: AppColors.deepPlum,
      onSurfaceVariant: const Color(0xFF7E728A),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFFFCFB),
      surfaceContainer: AppColors.softPink,
      surfaceContainerHigh: AppColors.dustyRose,
      surfaceContainerHighest: AppColors.dustyRose,
      outline: AppColors.mutedPurple,
      outlineVariant: AppColors.dustyRose,
    );
    return _build(scheme, cardColor: Colors.white);
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.mutedPurple,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.lavender,
      onPrimary: AppColors.deepPlum,
      primaryContainer: AppColors.deepPlum,
      onPrimaryContainer: AppColors.softPink,
      secondary: AppColors.mutedPurple,
      onSecondary: AppColors.plumNight,
      secondaryContainer: AppColors.plumRaised,
      onSecondaryContainer: AppColors.softPink,
      tertiary: AppColors.dustyRose,
      surface: AppColors.plumNight,
      onSurface: AppColors.softPink,
      onSurfaceVariant: const Color(0xFFBEB2C9),
      surfaceContainerLowest: AppColors.plumSurface,
      surfaceContainerLow: AppColors.plumSurface,
      surfaceContainer: AppColors.plumRaised,
      surfaceContainerHigh: AppColors.plumRaised,
      surfaceContainerHighest: const Color(0xFF473E50),
      outline: AppColors.mutedPurple,
      outlineVariant: const Color(0xFF473E50),
    );
    return _build(scheme, cardColor: AppColors.plumSurface);
  }

  static ThemeData _build(ColorScheme scheme, {required Color cardColor}) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      cardColor: cardColor,
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        headlineMedium: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: cardColor,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
        checkmarkColor: scheme.onPrimaryContainer,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide(color: scheme.secondary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: scheme.onSurface,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.deepPlum,
        contentTextStyle: const TextStyle(color: AppColors.warmCream),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        dividerColor: scheme.outlineVariant,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
        tabAlignment: TabAlignment.start,
      ),
    );
  }
}
