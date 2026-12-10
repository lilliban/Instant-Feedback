import 'package:flutter/material.dart';

/// Design tokens from the Figma file: deep green for good, plum for bad.
abstract final class Brand {
  static const green = Color(0xFF0A6648);
  static const deepGreen = Color(0xFF064A35);

  /// Light green used on top of the dark green (selected chips, highlights).
  static const lime = Color(0xFFCFE8DA);
  static const limeEdge = Color(0xFFB5D9C4);

  /// Stars the user has earned or given.
  static const coral = Color(0xFFF2A33C);
  static const tint = Color(0xFFE6F4EE);
  static const background = Color(0xFFF7F7F5);
  static const ink = Color(0xFF14181C);
  static const secondary = Color(0xFF55655F);
  static const muted = Color(0xFF8E9B96);
  static const track = Color(0xFFE8E9E6);
  static const plum = Color(0xFF7A3B69);
  static const deepPlum = Color(0xFF5E2A50);
  static const low = plum;
  static const lowTint = Color(0xFFF3E7F0);
  static const lowTrack = Color(0xFFE6D3E1);

  static const cardShadow = [
    BoxShadow(color: Color(0x0D0F1721), offset: Offset(0, 2), blurRadius: 8),
  ];
}

/// Montserrat is a variable font: the weight must be set on its `wght` axis.
TextStyle text(
  double size, [
  FontWeight weight = FontWeight.w400,
  Color color = Brand.ink,
]) => TextStyle(
  fontFamily: 'Montserrat',
  fontSize: size,
  color: color,
  fontWeight: weight,
  fontVariations: [FontVariation('wght', weight.value.toDouble())],
);

ThemeData appTheme() {
  const noLine = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
    borderSide: BorderSide.none,
  );
  return ThemeData(
    fontFamily: 'Montserrat',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Brand.green,
    ).copyWith(primary: Brand.green, surface: Brand.background),
    scaffoldBackgroundColor: Brand.background,
    textTheme: TextTheme(
      bodyLarge: text(15),
      bodyMedium: text(14),
      bodySmall: text(12, FontWeight.w400, Brand.secondary),
      labelLarge: text(15, FontWeight.w700),
      titleMedium: text(16, FontWeight.w700),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: noLine,
      enabledBorder: noLine,
      hintStyle: text(14, FontWeight.w400, Brand.muted),
      labelStyle: text(14, FontWeight.w400, Brand.muted),
    ),
  );
}
