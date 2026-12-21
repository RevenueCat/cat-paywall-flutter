import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Same tokens as the Compose sample's CatArticleColors (light and dark).
@immutable
class CatColors extends ThemeExtension<CatColors> {
  const CatColors({
    required this.primary,
    required this.background,
    required this.backgroundLight,
    required this.backgroundDark,
    required this.black,
    required this.white,
    required this.white56,
    required this.white70,
  });

  static const light = CatColors(
    primary: Color(0xFFF2545B),
    background: Color(0xFFF4EBF4),
    backgroundLight: Color(0xFFD0C7C7),
    backgroundDark: Color(0xFFFFFFFF),
    black: Color(0xFF000000),
    white: Color(0xFFFFFFFF),
    white56: Color.fromRGBO(0, 0, 0, 0.56),
    white70: Color.fromRGBO(0, 0, 0, 0.70),
  );

  static const dark = CatColors(
    primary: Color(0xFFF2545B),
    background: Color(0xFF2B292B),
    backgroundLight: Color(0xFF424242),
    backgroundDark: Color(0xFF212121),
    black: Color(0xFFFFFFFF),
    white: Color(0xFF000000),
    white56: Color.fromRGBO(255, 255, 255, 0.56),
    white70: Color.fromRGBO(255, 255, 255, 0.70),
  );

  final Color primary;
  final Color background;
  final Color backgroundLight;
  final Color backgroundDark;

  /// Main text color. Named like the Compose token, so it inverts in dark
  /// mode.
  final Color black;
  final Color white;
  final Color white56;
  final Color white70;

  @override
  CatColors copyWith({
    Color? primary,
    Color? background,
    Color? backgroundLight,
    Color? backgroundDark,
    Color? black,
    Color? white,
    Color? white56,
    Color? white70,
  }) => CatColors(
    primary: primary ?? this.primary,
    background: background ?? this.background,
    backgroundLight: backgroundLight ?? this.backgroundLight,
    backgroundDark: backgroundDark ?? this.backgroundDark,
    black: black ?? this.black,
    white: white ?? this.white,
    white56: white56 ?? this.white56,
    white70: white70 ?? this.white70,
  );

  @override
  CatColors lerp(CatColors? other, double t) {
    if (other == null) return this;
    return CatColors(
      primary: Color.lerp(primary, other.primary, t)!,
      background: Color.lerp(background, other.background, t)!,
      backgroundLight: Color.lerp(backgroundLight, other.backgroundLight, t)!,
      backgroundDark: Color.lerp(backgroundDark, other.backgroundDark, t)!,
      black: Color.lerp(black, other.black, t)!,
      white: Color.lerp(white, other.white, t)!,
      white56: Color.lerp(white56, other.white56, t)!,
      white70: Color.lerp(white70, other.white70, t)!,
    );
  }
}

/// Colors that do not change with the color scheme.
abstract final class FixedColors {
  static const absoluteWhite = Color(0xFFFFFFFF);
  static const absoluteBlack = Color(0xFF000000);
  static const scrim = Color.fromRGBO(0, 0, 0, 0.65);
  static const primaryTint = Color.fromRGBO(242, 84, 91, 0.10);
  static const limitBackground = Color(0xFFFFF3CD);
  static const limitText = Color(0xFF856404);
  static const gold = Color(0xFFFFD700);
  static const goldTint = Color.fromRGBO(255, 215, 0, 0.15);
  static const green = Color(0xFF4CAF50);
  static const greenTint = Color.fromRGBO(76, 175, 80, 0.10);
  static const gray = Color(0xFF888888);
  static const lightGrayTint = Color.fromRGBO(204, 204, 204, 0.20);
  static const error = Color(0xFFD32F2F);
}

extension CatColorsContext on BuildContext {
  CatColors get catColors => Theme.of(this).extension<CatColors>()!;
}

ThemeData catTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark
      ? CatColors.dark
      : CatColors.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: colors.primary,
    brightness: brightness,
  ).copyWith(primary: colors.primary, surface: colors.background);
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    extensions: [colors],
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF2545B),
      foregroundColor: FixedColors.absoluteWhite,
      iconTheme: IconThemeData(color: FixedColors.absoluteWhite),
      actionsIconTheme: IconThemeData(color: FixedColors.absoluteWhite),
      titleTextStyle: TextStyle(
        color: FixedColors.absoluteWhite,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      // White status bar icons on the red header, in both color schemes.
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
  );
}
