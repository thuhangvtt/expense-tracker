import 'package:flutter/material.dart';
import 'app_color.dart';

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color background;
  final Color card;
  final Color elevated;
  final Color field;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color overlay;
  final Color shadow;
  final Color primarySurface;
  final Color errorSurface;
  final Color incomeSurface;

  const AppThemeColors({
    required this.background,
    required this.card,
    required this.elevated,
    required this.field,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.overlay,
    required this.shadow,
    required this.primarySurface,
    required this.errorSurface,
    required this.incomeSurface,
  });

  static AppThemeColors light = AppThemeColors(
    background: AppColor.bgDefault,
    card: AppColor.bgCard,
    elevated: AppColor.bgElevated,
    field: AppColor.bgField,
    border: AppColor.borderDefault,
    divider: AppColor.dividerDefault,
    textPrimary: AppColor.textPrimary,
    textSecondary: AppColor.textSecondary,
    textHint: AppColor.textHint,
    iconPrimary: AppColor.iconPrimary,
    iconSecondary: AppColor.iconSecondary,
    overlay: AppColor.overlayLight,
    shadow: AppColor.black.withValues(alpha: 0.05),
    primarySurface: AppColor.primaryLight.withValues(alpha: 0.1),
    errorSurface: AppColor.error.withValues(alpha: 0.1),
    incomeSurface: AppColor.success.withValues(alpha: 0.1),
  );

  static AppThemeColors dark = AppThemeColors(
    background: AppColor.bgDark,
    card: AppColor.bgCardDark,
    elevated: AppColor.bgElevatedDark,
    field: AppColor.bgFieldDark,
    border: AppColor.borderDark,
    divider: AppColor.dividerDark,
    textPrimary: AppColor.textOnColor,
    textSecondary: AppColor.textOnColorSecondary,
    textHint: AppColor.textOnColorSecondary,
    iconPrimary: AppColor.iconOnColor,
    iconSecondary: AppColor.textOnColorSecondary,
    overlay: AppColor.overlayDark,
    shadow: AppColor.black.withValues(alpha: 0.3),
    primarySurface: AppColor.primaryLight.withValues(alpha: 0.2),
    errorSurface: AppColor.error.withValues(alpha: 0.2),
    incomeSurface: AppColor.success.withValues(alpha: 0.2),
  );

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? card,
    Color? elevated,
    Color? field,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textHint,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? overlay,
    Color? shadow,
    Color? primarySurface,
    Color? errorSurface,
    Color? incomeSurface,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      card: card ?? this.card,
      elevated: elevated ?? this.elevated,
      field: field ?? this.field,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      overlay: overlay ?? this.overlay,
      shadow: shadow ?? this.shadow,
      primarySurface: primarySurface ?? this.primarySurface,
      errorSurface: errorSurface ?? this.errorSurface,
      incomeSurface: incomeSurface ?? this.incomeSurface,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      field: Color.lerp(field, other.field, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      primarySurface: Color.lerp(primarySurface, other.primarySurface, t)!,
      errorSurface: Color.lerp(errorSurface, other.errorSurface, t)!,
      incomeSurface: Color.lerp(incomeSurface, other.incomeSurface, t)!,
    );
  }
}

extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  AppThemeColors get colors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;
  TextTheme get textTheme => Theme.of(this).textTheme;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        extensions: [AppThemeColors.light],
        colorScheme: const ColorScheme.light(
          primary:          AppColor.primaryLight,
          onPrimary:        AppColor.textOnColor,
          primaryContainer: AppColor.primarySurface,
          secondary:        AppColor.primaryDark,
          onSecondary:      AppColor.textOnColor,
          surface:          AppColor.bgCard,
          onSurface:        AppColor.textPrimary,
          error:            AppColor.error,
          onError:          AppColor.textOnColor,
          outline:          AppColor.borderDefault,
        ),
        scaffoldBackgroundColor: AppColor.bgDefault,
        cardColor:               AppColor.bgCard,
        dividerColor:            AppColor.dividerDefault,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColor.primaryLight,
          foregroundColor: AppColor.textOnColor,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColor.textOnColor),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled:    true,
          fillColor: AppColor.bgField,
          hintStyle: const TextStyle(color: AppColor.textHint),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.borderDefault),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.primaryLight, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.error),
          ),
        ),
        textTheme: _textTheme(Brightness.light),
      );

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
        extensions: [AppThemeColors.dark],
        colorScheme: const ColorScheme.dark(
          primary:          AppColor.primaryLight,
          onPrimary:        AppColor.textOnColor,
          primaryContainer: AppColor.primaryDark,
          secondary:        AppColor.primaryLight,
          onSecondary:      AppColor.textOnColor,
          surface:          AppColor.bgCardDark,
          onSurface:        AppColor.textOnColor,
          error:            AppColor.error,
          onError:          AppColor.textOnColor,
          outline:          AppColor.borderDark,
        ),
        scaffoldBackgroundColor: AppColor.bgDark,
        cardColor:               AppColor.bgCardDark,
        dividerColor:            AppColor.dividerDark,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColor.bgCardDark,
          foregroundColor: AppColor.textOnColor,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColor.textOnColor),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled:    true,
          fillColor: AppColor.bgFieldDark,
          hintStyle: const TextStyle(color: AppColor.textOnColorSecondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.borderDark),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.primaryLight, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColor.error),
          ),
        ),
        textTheme: _textTheme(Brightness.dark),
      );

  static TextTheme _textTheme(Brightness b) {
    final primary   = b == Brightness.light ? AppColor.textPrimary   : AppColor.textOnColor;
    final secondary = b == Brightness.light ? AppColor.textSecondary : AppColor.textOnColorSecondary;
    final hint      = b == Brightness.light ? AppColor.textHint      : AppColor.textOnColorSecondary;
    return TextTheme(
      displayLarge:  TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: primary),
      displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primary),
      displaySmall:  TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: primary),
      headlineLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: primary),
      headlineMedium:TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: primary),
      titleLarge:    TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: primary),
      bodyLarge:     TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: primary),
      bodyMedium:    TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: secondary),
      bodySmall:     TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: hint),
      labelLarge:    TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: secondary),
    );
  }
}
