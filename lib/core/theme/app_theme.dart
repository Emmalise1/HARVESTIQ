import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

class AppRadius {
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;
}

class AppInputs {
  static const TextStyle text = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: AppColors.inputText,
  );
}

class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: AppColors.shadow, blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x1F153D2E), blurRadius: 26, offset: Offset(0, 10)),
  ];
}

class AppFonts {
  static const String heading = 'Manrope';
  static const String body = 'Inter';
}

TextTheme _textTheme(TextTheme base, double scale) {
  TextStyle heading(double size, double weight, double height, {double? tracking, Color? color}) {
    return TextStyle(
      fontFamily: AppFonts.heading,
      fontSize: size * scale,
      fontWeight: FontWeight.values[weight.toInt().clamp(1, 9) - 1],
      height: height,
      letterSpacing: tracking,
      color: color,
    );
  }

  TextStyle body(double size, double weight, double height, {Color? color}) {
    return TextStyle(
      fontFamily: AppFonts.body,
      fontSize: size * scale,
      fontWeight: FontWeight.values[weight.toInt().clamp(1, 9) - 1],
      height: height,
      color: color,
    );
  }

  return base.copyWith(
    displayLarge: heading(44, 8, 1.05, tracking: -1.2, color: AppColors.textPrimary),
    displayMedium: heading(36, 8, 1.08, tracking: -0.8, color: AppColors.textPrimary),
    headlineLarge: heading(30, 7, 1.15, tracking: -0.5, color: AppColors.textPrimary),
    headlineMedium: heading(26, 7, 1.2, tracking: -0.4, color: AppColors.textPrimary),
    headlineSmall: heading(22, 7, 1.25, tracking: -0.2, color: AppColors.textPrimary),
    titleLarge: heading(19, 7, 1.3, color: AppColors.textPrimary),
    titleMedium: heading(16, 7, 1.35, color: AppColors.textPrimary),
    titleSmall: heading(14, 7, 1.35, color: AppColors.textPrimary),
    bodyLarge: body(16, 4, 1.55, color: AppColors.textPrimary),
    bodyMedium: body(14, 4, 1.5, color: AppColors.textPrimary),
    bodySmall: body(12.5, 4, 1.45, color: AppColors.textSecondary),
    labelLarge: body(15, 6, 1.3, color: AppColors.textPrimary),
    labelMedium: body(13, 6, 1.3, color: AppColors.textPrimary),
    labelSmall: body(11.5, 6, 1.3, color: AppColors.textSecondary),
  );
}

class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.forest,
      onPrimary: AppColors.white,
      secondary: AppColors.leaf,
      onSecondary: AppColors.white,
      tertiary: AppColors.terracotta,
      onTertiary: AppColors.white,
      error: AppColors.danger,
      onError: AppColors.white,
      surface: AppColors.ivory,
      onSurface: AppColors.charcoal,
      surfaceContainerHighest: AppColors.cream,
      surfaceContainerHigh: AppColors.cream,
      surfaceContainerLow: AppColors.white,
      surfaceContainer: AppColors.white,
      outline: AppColors.border,
      outlineVariant: AppColors.divider,
    );

    final base = ThemeData(brightness: Brightness.light, colorScheme: scheme, useMaterial3: true);
    final textTheme = _textTheme(base.textTheme, 1);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.ivory,
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.ivory,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.charcoal,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.forest,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.sage,
          disabledForegroundColor: AppColors.tertiary,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: AppSpace.md),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forest,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: AppSpace.md),
          side: const BorderSide(color: AppColors.forest),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.forest,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.forest,
        elevation: 3,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.forest,
        selectionColor: AppColors.leaf.withValues(alpha: 0.28),
        selectionHandleColor: AppColors.forest,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.lg),
        hintStyle: textTheme.bodyLarge?.copyWith(color: AppColors.tertiary),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.secondary),
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.forest),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.forest, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.forest,
        checkmarkColor: AppColors.white,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.white
                : AppColors.textPrimary,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.ivory,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyLarge,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.forest,
        unselectedLabelColor: AppColors.secondary,
        labelStyle: textTheme.titleSmall,
        unselectedLabelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        indicatorColor: AppColors.forest,
        dividerColor: AppColors.divider,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.charcoal,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.leaf),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.white : AppColors.tertiary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.leaf : AppColors.sage,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.forest : AppColors.white,
        ),
        side: const BorderSide(color: AppColors.border, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      listTileTheme: const ListTileThemeData(
        tileColor: AppColors.white,
        iconColor: AppColors.forest,
        textColor: AppColors.charcoal,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
