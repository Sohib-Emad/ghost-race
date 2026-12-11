import 'package:flutter/material.dart';

/// Single source of truth for colour. One accent, a cool neutral ramp, no gradients.
class AppPalette {
  const AppPalette._();

  static const Color bg = Color(0xFF0A0B0D);
  static const Color surface = Color(0xFF0F1114);
  static const Color surfaceRaised = Color(0xFF15181C);
  static const Color hairline = Color(0xFF22262D);
  static const Color hairlineStrong = Color(0xFF333A44);
  static const Color textPrimary = Color(0xFFECEEF2);
  static const Color textSecondary = Color(0xFF9BA3B0);
  static const Color textMuted = Color(0xFF5D6572);
  static const Color accent = Color(0xFFFF6A2B);
  static const Color accentSoft = Color(0x33FF6A2B);
  static const Color ink = Color(0xFF140A05);
  static const Color ghost = Color(0xFFB3BBC7);
}

/// 4px base scale. Every gap in the app comes from here.
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppType {
  const AppType._();

  /// No bundled fonts: the app uses the platform stack (Roboto on Android and
  /// web, SF on iOS) so a fresh clone builds with zero asset dependencies.
  /// Numerals keep tabular figures, so a ticking clock does not jitter.
  static const String? sans = null;
  static const String? mono = null;

  static const TextStyle micro = TextStyle(
    fontSize: 10,
    height: 1.2,
    letterSpacing: 1.4,
    fontWeight: FontWeight.w600,
    color: AppPalette.textMuted,
  );

  static const TextStyle label = TextStyle(
    fontSize: 12,
    height: 1.3,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w500,
    color: AppPalette.textSecondary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13,
    height: 1.45,
    color: AppPalette.textSecondary,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontSize: 13,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: AppPalette.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontSize: 15,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: AppPalette.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: AppPalette.textPrimary,
  );

  /// Tabular monospace for anything that ticks.
  static TextStyle numeric(
    double size, {
    Color color = AppPalette.textPrimary,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = -0.6,
  }) {
    return TextStyle(
      fontSize: size,
      height: 1.0,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }
}

class AppTheme {
  const AppTheme._();

  static ThemeData get dark {
    const ColorScheme scheme = ColorScheme.dark(
      primary: AppPalette.accent,
      onPrimary: AppPalette.ink,
      secondary: AppPalette.accent,
      onSecondary: AppPalette.ink,
      surface: AppPalette.surface,
      onSurface: AppPalette.textPrimary,
      error: Color(0xFFE5484D),
      onError: AppPalette.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.bg,
      canvasColor: AppPalette.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: const Color(0x0DFFFFFF),
      dividerColor: AppPalette.hairline,
      visualDensity: VisualDensity.compact,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppPalette.accent,
        selectionColor: AppPalette.accentSoft,
        selectionHandleColor: AppPalette.accent,
      ),
      sliderTheme: const SliderThemeData(
        trackHeight: 2,
        activeTrackColor: AppPalette.accent,
        inactiveTrackColor: AppPalette.hairlineStrong,
        thumbColor: AppPalette.accent,
        overlayColor: Colors.transparent,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 5),
        trackShape: RectangularSliderTrackShape(),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll<double>(4),
        thumbColor: const WidgetStatePropertyAll<Color>(AppPalette.hairlineStrong),
        radius: const Radius.circular(0),
        crossAxisMargin: 0,
      ),
      tooltipTheme: const TooltipThemeData(
        decoration: BoxDecoration(color: AppPalette.surfaceRaised, borderRadius: BorderRadius.all(Radius.circular(3))),
        textStyle: TextStyle(fontSize: 11.5, color: AppPalette.textPrimary),
        waitDuration: Duration(milliseconds: 350),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.surfaceRaised,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        hintStyle: AppType.body.copyWith(color: AppPalette.textMuted),
        border: _inputBorder(AppPalette.hairline),
        enabledBorder: _inputBorder(AppPalette.hairline),
        focusedBorder: _inputBorder(AppPalette.accent),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(3),
      borderSide: BorderSide(color: color),
    );
  }
}
