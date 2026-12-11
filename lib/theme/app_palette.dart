import 'package:flutter/material.dart';

/// Token warna semantik aplikasi.
///
/// Semua layar wajib memakai token ini lewat `context.palette` agar mode
/// terang/gelap konsisten dan tidak ada warna hardcoded yang tertinggal.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceSubtle,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textFaint,
    required this.primary,
    required this.primarySoft,
    required this.primaryBorder,
    required this.onPrimary,
    required this.brandStart,
    required this.brandEnd,
    required this.success,
    required this.successSoft,
    required this.successBorder,
    required this.error,
    required this.errorSoft,
    required this.errorBorder,
    required this.warning,
    required this.warningSoft,
    required this.shadow,
    required this.heroGlow,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceSubtle;
  final Color border;
  final Color borderStrong;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textFaint;

  final Color primary;
  final Color primarySoft;
  final Color primaryBorder;
  final Color onPrimary;

  final Color brandStart;
  final Color brandEnd;

  final Color success;
  final Color successSoft;
  final Color successBorder;
  final Color error;
  final Color errorSoft;
  final Color errorBorder;
  final Color warning;
  final Color warningSoft;

  final Color shadow;
  final Color heroGlow;

  List<Color> get brandGradient => [brandStart, brandEnd];

  /// Warna teks di atas gradien merek (selalu terang).
  static const Color onBrand = Colors.white;

  static const AppPalette light = AppPalette(
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF1F5F9),
    surfaceSubtle: Color(0xFFF8F9FF),
    border: Color(0xFFE2E8F0),
    borderStrong: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF5C6B80),
    textFaint: Color(0xFF64748B),
    primary: Color(0xFF6D4AE0),
    primarySoft: Color(0x146D4AE0),
    primaryBorder: Color(0x406D4AE0),
    onPrimary: Color(0xFFFFFFFF),
    brandStart: Color(0xFF7C3AED),
    brandEnd: Color(0xFF5B54E8),
    success: Color(0xFF047857),
    successSoft: Color(0xFFECFDF5),
    successBorder: Color(0xFFBBF7D0),
    error: Color(0xFFB91C1C),
    errorSoft: Color(0xFFFEF2F2),
    errorBorder: Color(0xFFFECACA),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFFFBEB),
    shadow: Color(0x0D000000),
    heroGlow: Color(0xFFEEF2FF),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF0B1020),
    surface: Color(0xFF151C2E),
    surfaceAlt: Color(0xFF1C2438),
    surfaceSubtle: Color(0xFF171E31),
    border: Color(0xFF263149),
    borderStrong: Color(0xFF33415C),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFC3CDDD),
    textMuted: Color(0xFF94A3B8),
    textFaint: Color(0xFF8592A6),
    primary: Color(0xFFA78BFA),
    primarySoft: Color(0x24A78BFA),
    primaryBorder: Color(0x59A78BFA),
    onPrimary: Color(0xFF0B1020),
    brandStart: Color(0xFF7C3AED),
    brandEnd: Color(0xFF5B54E8),
    success: Color(0xFF34D399),
    successSoft: Color(0x1F34D399),
    successBorder: Color(0x5934D399),
    error: Color(0xFFF87171),
    errorSoft: Color(0x1FF87171),
    errorBorder: Color(0x59F87171),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0x1FFBBF24),
    shadow: Color(0x66000000),
    heroGlow: Color(0xFF1B2540),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceSubtle,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textFaint,
    Color? primary,
    Color? primarySoft,
    Color? primaryBorder,
    Color? onPrimary,
    Color? brandStart,
    Color? brandEnd,
    Color? success,
    Color? successSoft,
    Color? successBorder,
    Color? error,
    Color? errorSoft,
    Color? errorBorder,
    Color? warning,
    Color? warningSoft,
    Color? shadow,
    Color? heroGlow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      primaryBorder: primaryBorder ?? this.primaryBorder,
      onPrimary: onPrimary ?? this.onPrimary,
      brandStart: brandStart ?? this.brandStart,
      brandEnd: brandEnd ?? this.brandEnd,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      successBorder: successBorder ?? this.successBorder,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      errorBorder: errorBorder ?? this.errorBorder,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      shadow: shadow ?? this.shadow,
      heroGlow: heroGlow ?? this.heroGlow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      surfaceSubtle: mix(surfaceSubtle, other.surfaceSubtle),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textMuted: mix(textMuted, other.textMuted),
      textFaint: mix(textFaint, other.textFaint),
      primary: mix(primary, other.primary),
      primarySoft: mix(primarySoft, other.primarySoft),
      primaryBorder: mix(primaryBorder, other.primaryBorder),
      onPrimary: mix(onPrimary, other.onPrimary),
      brandStart: mix(brandStart, other.brandStart),
      brandEnd: mix(brandEnd, other.brandEnd),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      successBorder: mix(successBorder, other.successBorder),
      error: mix(error, other.error),
      errorSoft: mix(errorSoft, other.errorSoft),
      errorBorder: mix(errorBorder, other.errorBorder),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      shadow: mix(shadow, other.shadow),
      heroGlow: mix(heroGlow, other.heroGlow),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
