import 'package:flutter/material.dart';

// Palette éditoriale : encre, ivoire, pierre et sauge.
const kBlack = Color(0xFF202522);
const kGrey = Color(0xFF737B75);
const kLine = Color(0xFFE2E6E1);
const kSoft = Color(0xFFF1F3F0);
const kAccent = Color(0xFF65786B);
const kCanvas = Color(0xFFFAFBF9);

ThemeData buildTheme() {
  const body = TextStyle(fontFamily: 'Inter', color: kBlack);
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, letterSpacing: -1.5, color: kBlack),
      headlineLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, letterSpacing: -0.8, color: kBlack),
      titleLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: kBlack),
      bodyLarge: body,
      bodyMedium: body,
      labelLarge: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, letterSpacing: 1, color: kBlack),
    ),
    colorScheme: const ColorScheme.light(
      primary: kBlack,
      onPrimary: Colors.white,
      secondary: kAccent,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: kBlack,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: kCanvas,
      surfaceContainer: kSoft,
      outline: kLine,
    ),
    scaffoldBackgroundColor: kCanvas,
    dividerColor: kLine,
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: kBlack),
    appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: kBlack, elevation: 0, scrolledUnderElevation: 0, centerTitle: true, shape: Border(bottom: BorderSide(color: kLine)), titleTextStyle: TextStyle(fontFamily: 'Inter', color: kBlack, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 4)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: kSoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      labelStyle: const TextStyle(fontSize: 12, color: kGrey), hintStyle: const TextStyle(fontSize: 12, color: kGrey),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: const BorderSide(color: kBlack)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: kBlack, foregroundColor: Colors.white, elevation: 0, minimumSize: const Size.fromHeight(52), shape: const RoundedRectangleBorder(), textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.1))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: kBlack, minimumSize: const Size.fromHeight(52), side: const BorderSide(color: kBlack), shape: const RoundedRectangleBorder(), textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1))),
    snackBarTheme: const SnackBarThemeData(backgroundColor: kBlack, contentTextStyle: TextStyle(color: Colors.white), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder()),
  );
}
