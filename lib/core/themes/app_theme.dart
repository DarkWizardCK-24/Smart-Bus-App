import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// The single light theme. There is intentionally no dark theme.
ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.royal,
    onPrimary: AppColors.white,
    primaryContainer: AppColors.softBlue,
    onPrimaryContainer: AppColors.navy,
    secondary: AppColors.navy,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.softBlue,
    onSecondaryContainer: AppColors.navy,
    tertiary: AppColors.sky,
    onTertiary: AppColors.white,
    error: AppColors.error,
    onError: AppColors.white,
    errorContainer: AppColors.errorSoft,
    onErrorContainer: AppColors.error,
    surface: AppColors.white,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: AppColors.blueGrey,
    surfaceContainer: AppColors.blueGrey,
    surfaceContainerHigh: AppColors.white,
    surfaceContainerHighest: AppColors.blueGrey,
    outline: AppColors.border,
    outlineVariant: AppColors.divider,
    shadow: Color(0xFF0F172A),
    inverseSurface: AppColors.navy,
    onInverseSurface: AppColors.white,
    inversePrimary: AppColors.sky,
  );

  TextStyle h(double size, FontWeight w, {double height = 1.2}) => TextStyle(
        fontFamily: Fonts.heading,
        fontSize: size,
        fontWeight: w,
        height: height,
        color: AppColors.textPrimary,
        letterSpacing: -0.2,
      );
  TextStyle b(double size, FontWeight w, {Color? color}) => TextStyle(
        fontFamily: Fonts.body,
        fontSize: size,
        fontWeight: w,
        height: 1.35,
        color: color ?? AppColors.textPrimary,
      );

  final textTheme = TextTheme(
    displayLarge: h(40, FontWeight.w800),
    displayMedium: h(34, FontWeight.w800),
    displaySmall: h(26, FontWeight.w800),
    headlineLarge: h(24, FontWeight.w800),
    headlineMedium: h(20, FontWeight.w800),
    headlineSmall: h(18, FontWeight.w700),
    titleLarge: h(17, FontWeight.w700),
    titleMedium: h(14.5, FontWeight.w700),
    titleSmall: h(13, FontWeight.w700),
    bodyLarge: b(14, FontWeight.w400),
    bodyMedium: b(13, FontWeight.w400),
    bodySmall: b(12, FontWeight.w400, color: AppColors.textSecondary),
    labelLarge: b(13.5, FontWeight.w600),
    labelMedium: b(12, FontWeight.w600),
    labelSmall: b(11, FontWeight.w600, color: AppColors.textSecondary),
  );

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.md),
    borderSide: const BorderSide(color: AppColors.border),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    fontFamily: Fonts.body,
    textTheme: textTheme,
    scaffoldBackgroundColor: AppColors.blueGrey,
    canvasColor: AppColors.white,
    splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.blueGrey,
      foregroundColor: AppColors.night,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: h(19, FontWeight.w800).copyWith(color: AppColors.night),
      toolbarHeight: 52,
      titleSpacing: Space.md,
    ),
    cardTheme: CardThemeData(
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: Radii.card),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: AppColors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: Space.md, vertical: 11),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.royal, width: 1.6)),
      errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.error)),
      focusedErrorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.error, width: 1.6)),
      labelStyle: b(14, FontWeight.w500, color: AppColors.textSecondary),
      hintStyle: b(14, FontWeight.w400, color: AppColors.textMuted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(56, 42),
        backgroundColor: AppColors.royal,
        foregroundColor: AppColors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        textStyle: b(13.5, FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: Radii.card),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(56, 40),
        foregroundColor: AppColors.royal,
        side: const BorderSide(color: AppColors.softBlue, width: 1.4),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: b(13, FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: Radii.card),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.royal,
        minimumSize: const Size(44, 36),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        textStyle: b(13, FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.white,
      selectedColor: AppColors.softBlue,
      side: const BorderSide(color: AppColors.border),
      labelStyle: b(12, FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.royal,
      unselectedLabelColor: AppColors.textMuted,
      indicatorColor: AppColors.royal,
      labelStyle: b(13, FontWeight.w700),
      unselectedLabelStyle: b(13, FontWeight.w600),
      dividerColor: AppColors.divider,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: Radii.cardLg),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.navy,
      contentTextStyle: b(14, FontWeight.w500, color: AppColors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(
        color: AppColors.divider, thickness: 1, space: 1),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.royal,
      dense: true,
      minVerticalPadding: 6,
      minLeadingWidth: 24,
      horizontalTitleGap: 12,
      contentPadding: EdgeInsets.symmetric(horizontal: Space.md),
    ),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.royal),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.softBlue,
      height: 56,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            size: 23,
            color: s.contains(WidgetState.selected) ? AppColors.royal : AppColors.textMuted,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected)
          ? b(11.5, FontWeight.w700, color: AppColors.royal)
          : b(11.5, FontWeight.w600, color: AppColors.textMuted)),
    ),
  );
}
