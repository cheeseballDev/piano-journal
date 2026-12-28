import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:piano_journal/core/theme/app_colors.dart';

abstract final class AppTheme {
  static const String fontFamily = 'Nunito';
  static const BorderRadius cornerRadius = BorderRadius.all(
    Radius.circular(12),
  );

  static final ShadThemeData light = _buildTheme(
    brightness: Brightness.light,
    colorScheme: const ShadStoneColorScheme.light(
      primary: AppColors.sand,
      primaryForeground: AppColors.ink,
      secondary: AppColors.sandMuted,
      muted: AppColors.sandMuted,
      accent: AppColors.sandMuted,
      border: AppColors.sandBorder,
      input: AppColors.sandBorder,
      destructive: AppColors.coral,
    ),
  );

  static final ShadThemeData dark = _buildTheme(
    brightness: Brightness.dark,
    colorScheme: const ShadStoneColorScheme.dark(
      primary: AppColors.sand,
      primaryForeground: AppColors.ink,
      destructive: AppColors.coral,
    ),
  );

  static ShadThemeData _buildTheme({
    required Brightness brightness,
    required ShadColorScheme colorScheme,
  }) {
    return ShadThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      radius: cornerRadius,
      textTheme: ShadTextTheme(
        family: fontFamily,
        muted: ShadTextDefaultTheme.muted(family: fontFamily)
            .copyWith(color: colorScheme.mutedForeground),
      ),
      inputTheme: ShadInputTheme(
        style: TextStyle(color: colorScheme.foreground),
      ),
    );
  }
}
