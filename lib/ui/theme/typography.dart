import 'package:flutter/material.dart';

import 'colors.dart';

const String poppins = 'Poppins';

/// Explicit Poppins style, used the way the Compose screens use inline
/// `TextStyle(fontFamily = Poppins, fontSize = ...)`.
TextStyle poppinsStyle({
  double fontSize = 13,
  FontWeight fontWeight = FontWeight.w400,
  Color color = neutralDark,
  double? height,
  double? letterSpacing,
}) =>
    TextStyle(
      fontFamily: poppins,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height == null ? null : height / fontSize,
      letterSpacing: letterSpacing,
    );

TextTheme buildTextTheme() => const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w700,
        fontSize: 32,
      ),
      headlineMedium: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w600,
        fontSize: 24,
      ),
      titleLarge: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w600,
        fontSize: 20,
      ),
      titleMedium: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w500,
        fontSize: 16,
      ),
      bodyLarge: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w400,
        fontSize: 16,
      ),
      bodyMedium: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w400,
        fontSize: 14,
      ),
      labelLarge: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w500,
        fontSize: 14,
      ),
      labelSmall: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w300,
        fontSize: 11,
      ),
    );
