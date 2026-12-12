import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

ThemeData buildAppTheme() {
  // Headings use a tall serif like the showroom lettering; everything else
  // stays in DM Sans so tables and forms are easy to read.
  final baseTextTheme = GoogleFonts.dmSansTextTheme().apply(
    bodyColor: AppColors.textPrimary,
    displayColor: AppColors.ink,
  );
  final textTheme = baseTextTheme.copyWith(
    headlineLarge: GoogleFonts.cormorantGaramond(
      fontSize: 52,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      height: 1.15,
      letterSpacing: -0.5,
    ),
    headlineMedium: GoogleFonts.cormorantGaramond(
      fontSize: 38,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      height: 1.15,
      letterSpacing: -0.2,
    ),
    headlineSmall: GoogleFonts.cormorantGaramond(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      height: 1.15,
      letterSpacing: 0,
    ),
    titleLarge: GoogleFonts.cormorantGaramond(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
      height: 1.15,
      letterSpacing: 0,
    ),
    titleMedium: GoogleFonts.dmSans(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    titleSmall: GoogleFonts.dmSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    bodyLarge: GoogleFonts.dmSans(
      fontSize: 15,
      color: AppColors.textPrimary,
      height: 1.5,
    ),
    bodyMedium: GoogleFonts.dmSans(
      fontSize: 14,
      color: AppColors.textSecondary,
      height: 1.45,
    ),
    bodySmall: GoogleFonts.dmSans(
      fontSize: 12.5,
      color: AppColors.textSecondary,
      height: 1.4,
    ),
    labelLarge: GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600),
    labelMedium: GoogleFonts.dmSans(
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
      color: AppColors.textSecondary,
    ),
  );

  // Fixed-width digits everywhere so amounts line up in columns.
  const tabular = [FontFeature.tabularFigures(), FontFeature.liningFigures()];
  TextStyle? tab(TextStyle? style) => style?.copyWith(fontFeatures: tabular);
  final appTextTheme = textTheme.copyWith(
    displayLarge: tab(textTheme.displayLarge),
    displayMedium: tab(textTheme.displayMedium),
    displaySmall: tab(textTheme.displaySmall),
    headlineLarge: tab(textTheme.headlineLarge),
    headlineMedium: tab(textTheme.headlineMedium),
    headlineSmall: tab(textTheme.headlineSmall),
    titleLarge: tab(textTheme.titleLarge),
    titleMedium: tab(textTheme.titleMedium),
    titleSmall: tab(textTheme.titleSmall),
    bodyLarge: tab(textTheme.bodyLarge),
    bodyMedium: tab(textTheme.bodyMedium),
    bodySmall: tab(textTheme.bodySmall),
    labelLarge: tab(textTheme.labelLarge),
    labelMedium: tab(textTheme.labelMedium),
    labelSmall: tab(textTheme.labelSmall),
  );

  const radius = 10.0;
  final roundedShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.secondary,
      secondary: AppColors.secondary,
      surface: AppColors.card,
    ),
    textTheme: appTextTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.appBar,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.ink,
      toolbarHeight: 64,
      shape: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
      },
    ),
    visualDensity: VisualDensity.standard,
    splashFactory: InkSparkle.splashFactory,
    dataTableTheme: DataTableThemeData(
      headingRowHeight: 44,
      dataRowMinHeight: 52,
      dataRowMaxHeight: 64,
      horizontalMargin: 18,
      columnSpacing: 28,
      dividerThickness: 0.6,
      headingRowColor: const WidgetStatePropertyAll(AppColors.surfaceTint),
      headingTextStyle: GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AppColors.textSecondary,
      ),
      dataTextStyle: GoogleFonts.dmSans(
        fontSize: 14,
        color: AppColors.ink,
        fontFeatures: tabular,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: GoogleFonts.cormorantGaramond(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: roundedShape,
      backgroundColor: AppColors.ink,
      contentTextStyle: GoogleFonts.dmSans(color: Colors.white, fontSize: 14),
      width: 440,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.ink.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: GoogleFonts.dmSans(color: Colors.white, fontSize: 12),
      waitDuration: const Duration(milliseconds: 400),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: roundedShape,
      textStyle: GoogleFonts.dmSans(fontSize: 14, color: AppColors.ink),
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.white),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.white,
        selectedBackgroundColor: AppColors.glaze,
        selectedForegroundColor: AppColors.ink,
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        shape: roundedShape,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.surfaceTint,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(6),
      radius: const Radius.circular(8),
      thumbColor: WidgetStatePropertyAll(
        AppColors.secondary.withValues(alpha: 0.35),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    cardColor: AppColors.card,
    dividerColor: AppColors.border,
    iconTheme: const IconThemeData(color: AppColors.ink),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: GoogleFonts.dmSans(color: AppColors.secondary, fontSize: 14),
      labelStyle: GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.goldLight,
        disabledBackgroundColor: AppColors.border,
        shape: roundedShape,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        textStyle: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.ink,
        shape: roundedShape,
        textStyle: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.primary),
        shape: roundedShape,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        textStyle: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppColors.ink),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceTint,
      selectedColor: AppColors.glaze,
      disabledColor: AppColors.surfaceTint,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: const BorderSide(color: AppColors.border),
      ),
      labelStyle: GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
