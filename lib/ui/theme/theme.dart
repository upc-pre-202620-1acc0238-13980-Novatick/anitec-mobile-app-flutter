import 'package:flutter/material.dart';

import 'colors.dart';
import 'typography.dart';

/// Port of `AniTecTheme`'s `LightColorScheme`. Dynamic color and the dark
/// scheme of the Kotlin theme are intentionally not ported.
ThemeData buildAniTecTheme() {
  const scheme = ColorScheme.light(
    primary: primaryGreen,
    onPrimary: Colors.white,
    primaryContainer: primaryGreenLight,
    onPrimaryContainer: primaryGreen,
    secondary: primaryGreenMedium,
    onSecondary: Colors.white,
    tertiary: primaryGreenAccent,
    onTertiary: neutralDark,
    surface: Colors.white,
    onSurface: neutralDark,
    surfaceContainerHighest: primaryGreenLight,
    onSurfaceVariant: neutralGrayDark,
    outline: neutralGrayLight,
    outlineVariant: neutralSlate,
    error: Color(0xFFB3261E),
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: appBackground,
    canvasColor: Colors.white,
    fontFamily: poppins,
    textTheme: buildTextTheme(),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: neutralDark,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: poppins,
        fontWeight: FontWeight.w600,
        fontSize: 18,
        color: neutralDark,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? primaryGreenAccent : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      side: const BorderSide(color: neutralSlate),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: primaryGreen),
    dividerColor: dividerGray,
  );
}
