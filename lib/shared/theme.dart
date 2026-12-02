import 'package:material_ui/material_ui.dart';

/// Design tokens from docs/DESIGN.md.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.primary,
    required this.primaryContrast,
    required this.warning,
    required this.danger,
    required this.safe,
  });

  final Color bg,
      surface,
      surfaceAlt,
      border,
      text,
      textMuted,
      primary,
      primaryContrast,
      warning,
      danger,
      safe;

  static const light = AppColors(
    bg: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEEF0F4),
    border: Color(0xFFDCE0E7),
    text: Color(0xFF1A1D23),
    textMuted: Color(0xFF5B6272),
    primary: Color(0xFF1F7A6D),
    primaryContrast: Color(0xFFFFFFFF),
    warning: Color(0xFFB7791F),
    danger: Color(0xFFB3382C),
    safe: Color(0xFF2F7D4F),
  );

  static const dark = AppColors(
    bg: Color(0xFF14171C),
    surface: Color(0xFF1C2027),
    surfaceAlt: Color(0xFF252A33),
    border: Color(0xFF323844),
    text: Color(0xFFE8EAEE),
    textMuted: Color(0xFF9AA1AF),
    primary: Color(0xFF3DB5A3),
    primaryContrast: Color(0xFF0B1F1C),
    warning: Color(0xFFE0A94A),
    danger: Color(0xFFE5695C),
    safe: Color(0xFF5CBF85),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) =>
      t < 0.5 ? this : (other as AppColors? ?? this);
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

const _fontFamily = 'Segoe UI Variable';
const _fontFallback = ['Segoe UI'];

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.primaryContrast,
    secondary: c.primary,
    onSecondary: c.primaryContrast,
    error: c.danger,
    onError: Colors.white,
    surface: c.surface,
    onSurface: c.text,
  );
  const base = TextTheme();
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    extensions: [c],
    dividerColor: c.border,
    textTheme: base.copyWith(
      headlineLarge: TextStyle(fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w600, color: c.text),
      titleLarge: TextStyle(fontSize: 20, height: 28 / 20, fontWeight: FontWeight.w600, color: c.text),
      titleMedium: TextStyle(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w600, color: c.text),
      bodyMedium: TextStyle(fontSize: 14, height: 20 / 14, color: c.text),
      bodySmall: TextStyle(fontSize: 12, height: 16 / 12, color: c.textMuted),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: c.border),
      ),
    ),
    // 2 px ring in the primary colour on keyboard focus (DESIGN.md, accessibility).
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.primaryContrast,
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ).copyWith(side: _focusRing(c, null)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.text,
        minimumSize: const Size(0, 36),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ).copyWith(side: _focusRing(c, BorderSide(color: c.border))),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: c.primary)
          .copyWith(side: _focusRing(c, null)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    focusColor: c.primary.withValues(alpha: 0.2),
  );
}

/// Monospace style for file paths.
TextStyle monoStyle(BuildContext context) => TextStyle(
      fontFamily: 'Cascadia Mono',
      fontFamilyFallback: const ['Consolas'],
      fontSize: 13,
      height: 18 / 13,
      color: context.colors.text,
    );

WidgetStateProperty<BorderSide?> _focusRing(AppColors c, BorderSide? normal) =>
    WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: c.primary, width: 2);
      }
      return normal;
    });
