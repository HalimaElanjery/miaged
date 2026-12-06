import 'package:flutter/material.dart';

// Direction éditoriale : encre, ivoire, gris chaud et accent taupe.
const kBlack = Color(0xFF191919);
const kGrey = Color(0xFF77736E);
const kLine = Color(0xFFE7E2DC);
const kSoft = Color(0xFFF3F0EC);
const kAccent = Color(0xFF9A806A);
const kCanvas = Color(0xFFFCFBF9);
const kPaper = Color(0xFFFFFFFF);

ThemeData buildTheme() {
  const body = TextStyle(fontFamily: 'Inter', color: kBlack);
  const display = TextStyle(
    fontFamily: 'Georgia',
    fontWeight: FontWeight.w400,
    height: 1.08,
    color: kBlack,
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: kCanvas,
    dividerColor: kLine,
    colorScheme: const ColorScheme.light(
      primary: kBlack,
      onPrimary: Colors.white,
      secondary: kAccent,
      onSecondary: Colors.white,
      surface: kPaper,
      onSurface: kBlack,
      surfaceContainerLowest: kPaper,
      surfaceContainerLow: kCanvas,
      surfaceContainer: kSoft,
      outline: kLine,
    ),
    textTheme: TextTheme(
      displayLarge: display.copyWith(fontSize: 60, letterSpacing: -1.8),
      displayMedium: display.copyWith(fontSize: 48, letterSpacing: -1.2),
      headlineLarge: display.copyWith(fontSize: 36, letterSpacing: -.8),
      headlineMedium: display.copyWith(fontSize: 28, letterSpacing: -.4),
      titleLarge: TextStyle(
        fontFamily: 'Inter',
        color: kBlack,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: body,
      bodyMedium: body,
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        color: kBlack,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kPaper,
      foregroundColor: kBlack,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      shape: Border(bottom: BorderSide(color: kLine)),
      titleTextStyle: TextStyle(
        fontFamily: 'Georgia',
        color: kBlack,
        fontSize: 22,
        letterSpacing: 3.5,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kPaper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      labelStyle: const TextStyle(fontSize: 12, color: kGrey),
      hintStyle: const TextStyle(fontSize: 12, color: kGrey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(1),
        borderSide: const BorderSide(color: kLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(1),
        borderSide: const BorderSide(color: kLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(1),
        borderSide: const BorderSide(color: kBlack),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kBlack,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(50),
        shape: const RoundedRectangleBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.5,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kBlack,
        minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: kBlack),
        shape: const RoundedRectangleBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: kBlack,
      contentTextStyle: TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(),
    ),
  );
}
