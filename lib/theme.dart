import 'package:flutter/material.dart';

const kBlack = Color(0xFF000000);
const kGrey = Color(0xFF767676);
const kLine = Color(0xFFE6E6E6);
const kSoft = Color(0xFFF5F5F5);
const kAccent = kBlack; // compatibilité avec l'ancien code

ThemeData buildTheme() {
  const labelStyle = TextStyle(fontSize: 11, letterSpacing: 1.5, color: kGrey);
  return ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: kBlack,
      onPrimary: Colors.white,
      secondary: kBlack,
      surface: Colors.white,
      onSurface: kBlack,
    ),
    scaffoldBackgroundColor: Colors.white,
    dividerColor: kLine,
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: kBlack),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: kBlack,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      shape: Border(bottom: BorderSide(color: kLine)),
      titleTextStyle: TextStyle(
        color: kBlack,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 5,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      labelStyle: labelStyle,
      hintStyle: labelStyle,
      floatingLabelStyle: TextStyle(
        fontSize: 12,
        letterSpacing: 1.5,
        color: kBlack,
      ),
      border: UnderlineInputBorder(borderSide: BorderSide(color: kLine)),
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: kLine)),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: kBlack),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kBlack,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kBlack,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: kBlack),
        shape: const RoundedRectangleBorder(),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: kBlack,
      contentTextStyle: TextStyle(color: Colors.white, letterSpacing: 1),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(),
    ),
  );
}
