import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'notice_colors.dart';

/// Builds the light and dark [ThemeData].
///
/// Both themes share one builder so that every component decision (chip
/// shape, snackbar style, text weights) is made once and only the colours
/// differ between modes.
abstract final class AppTheme {
  static const AppSpacing _spacing = AppSpacing();

  static ThemeData get light => _build(
    scheme:
        ColorScheme.fromSeed(
          seedColor: AppPalette.cyan,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppPalette.cyan,
          onPrimary: Colors.white,
          primaryContainer: AppPalette.cyanMist,
          onPrimaryContainer: AppPalette.ink,
          error: AppPalette.coral,
          onError: Colors.white,
          surface: AppPalette.lightSurface,
          onSurface: AppPalette.ink,
          onSurfaceVariant: AppPalette.lightMuted,
          surfaceContainerLowest: AppPalette.lightBackground,
          surfaceContainerHighest: AppPalette.lightSurfaceHigh,
          outline: AppPalette.lightMuted,
          outlineVariant: AppPalette.lightOutline,
          // The snackbar uses the inverse colours: dark ink, like the wireframe.
          inverseSurface: AppPalette.ink,
          onInverseSurface: Colors.white,
          inversePrimary: AppPalette.cyanBright,
        ),
    noticeColors: const NoticeColors(
      skeleton: AppPalette.lightSurfaceHigh,
      errorTint: AppPalette.coralMist,
      readOpacity: 0.55,
    ),
  );

  static ThemeData get dark => _build(
    scheme:
        ColorScheme.fromSeed(
          seedColor: AppPalette.cyan,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppPalette.cyanBright,
          onPrimary: AppPalette.ink,
          primaryContainer: AppPalette.darkCyanMist,
          onPrimaryContainer: AppPalette.darkText,
          error: AppPalette.coralBright,
          onError: AppPalette.ink,
          surface: AppPalette.darkSurface,
          onSurface: AppPalette.darkText,
          onSurfaceVariant: AppPalette.darkMuted,
          surfaceContainerLowest: AppPalette.darkBackground,
          surfaceContainerHighest: AppPalette.darkSurfaceHigh,
          outline: AppPalette.darkMuted,
          outlineVariant: AppPalette.darkOutline,
          inverseSurface: AppPalette.darkText,
          onInverseSurface: AppPalette.ink,
          inversePrimary: AppPalette.cyan,
        ),
    noticeColors: const NoticeColors(
      skeleton: AppPalette.darkSurfaceHigh,
      errorTint: AppPalette.darkCoralMist,
      readOpacity: 0.5,
    ),
  );

  static ThemeData _build({
    required ColorScheme scheme,
    required NoticeColors noticeColors,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
    );
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: text.titleMedium?.copyWith(height: 1.25),
      ),
      extensions: [_spacing, noticeColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainerLowest,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        showCheckmark: false,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        padding: EdgeInsets.symmetric(
          horizontal: _spacing.xs,
          vertical: _spacing.xxs,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_spacing.radiusSm),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          padding: EdgeInsets.symmetric(
            horizontal: _spacing.xl,
            vertical: _spacing.sm,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    );
  }
}
