
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/localization.dart';

abstract class AppStyle {
  static const primaryColor = const Color(0xFFAE8249);
  static const secondaryColor = const Color(0xFFBCC5CF);
  static const spacesColor = const Color(0xFFE8E8E8);

  static const redColor = const Color(0xFFFF5050);
  static const lightRedColor = const Color(0xFFF98B71);
  static const greyColor = Color(0xFF545454);
  static const lightGreyColor = Color(0xFFE6E6E6);
  static const whiteBackgroundColor = Color(0xFFf5f5f5);
  static const lightBackgroundColor = Color(0xFFFCFCFC);
  static const notificationBackgroundColor = Color(0xFFF6F6F6);

  static const lightBlackColor = Color(0xFF4A4A4A);
  static const orangeColor = Color(0xFFD95F30);

  static const blackTextColor = Color(0xFF000000);
  static const whiteColor = const Color(0xFFFFFFFF);
  static const greyTextColor = const Color(0xFF8A8A8A);
  static const lightGreyTextColor = const Color(0xFF9F9EA2);
  static const boldGreyTextColor = const Color(0xFF606060);

  static const blueTextColor = const Color(0xFF57A4FF);
  static const dividerColor = const Color(0xFFD8D8D8);

  static const goldColor = const Color(0xFFFFC107);
  static const boldGoldColor = const Color(0xFFF5A623);
  static const favoriteColor = const Color(0xFFE8421C);
  static const seenColor = const Color(0xFF7ED321);
  static const greenColor = const Color(0xFF37A755);


  static ThemeData lightTheme(AppLocalization local) => ThemeData(
        useMaterial3: true,
        primaryColor: primaryColor,
        dividerColor: dividerColor,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
        colorScheme: ColorScheme.light(
          brightness: Brightness.light,
          primary: primaryColor,
          secondary: secondaryColor,
          background: const Color(0xFFFFFFFF),
          error: redColor,
        ),
        fontFamily: local == AppLocalization.En ? 'Roboto' : 'Cairo',
        textTheme: TextTheme(
          displayLarge: const TextStyle(fontSize: 32, fontWeight: AppFontWeight.bold),
          displayMedium: const TextStyle(fontSize: 30, fontWeight: AppFontWeight.bold),
          displaySmall: const TextStyle(fontSize: 28, fontWeight: AppFontWeight.bold),
          headlineLarge: const TextStyle(fontSize: 24, fontWeight: AppFontWeight.bold),
          headlineMedium: const TextStyle(fontSize: 22, fontWeight: AppFontWeight.bold),
          headlineSmall: const TextStyle(fontSize: 20, fontWeight: AppFontWeight.bold),
          titleLarge: const TextStyle(fontSize: 18, fontWeight: AppFontWeight.regular),
          titleMedium: const TextStyle(fontSize: 17, fontWeight: AppFontWeight.regular),
          titleSmall: const TextStyle(fontSize: 15, fontWeight: AppFontWeight.regular),//
          bodyLarge: const TextStyle(fontSize: 14, fontWeight: AppFontWeight.regular),
          bodyMedium: const TextStyle(fontSize: 13, fontWeight: AppFontWeight.regular),
          bodySmall: const TextStyle(fontSize: 12, fontWeight: AppFontWeight.regular),
          labelLarge: const TextStyle(fontSize: 11, fontWeight: AppFontWeight.regular),
          labelMedium: const TextStyle(fontSize: 10, fontWeight: AppFontWeight.regular),
          labelSmall: const TextStyle(fontSize: 8, fontWeight: AppFontWeight.regular),
        ),
        checkboxTheme: CheckboxThemeData(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
            splashRadius: 25,
            side: BorderSide(color: primaryColor),
            fillColor: MaterialStatePropertyAll<Color>(primaryColor),
            checkColor: MaterialStatePropertyAll<Color>(Colors.white)),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          focusColor: secondaryColor,
          errorStyle: TextStyle(height: 0, color: redColor),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          hintStyle: TextStyle(fontSize: 13, color: secondaryColor),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: secondaryColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: lightGreyColor),
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(color: lightGreyColor),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: lightGreyColor),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: redColor),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: redColor),
          ),
        ),
      );

  static lightStatusBar() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: blackTextColor.withOpacity(0.8),
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  static darkStatusBar() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }

  static List<BoxShadow> boxShadow16 = [
    BoxShadow(
      offset: Offset(0, 3),
      blurRadius: 6,
      color: Colors.black.withOpacity(0.16),
    ),
  ];
}

abstract class AppFontWeight {
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight bold = FontWeight.w700;
}
