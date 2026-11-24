import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class AppInputFieldThemes {

  static InputDecorationTheme mainThemeDecoration() {
    return InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF8F8F8),
      focusColor: AppStyle.secondaryColor,
      errorStyle: TextStyle(height: 0, color: AppStyle.redColor),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintStyle: TextStyle(fontSize: 15, color: AppStyle.secondaryColor),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.secondaryColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.redColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.redColor),
      ),
    );
  }

  static InputDecorationTheme borderLessDecoration() {
    return InputDecorationTheme(
      focusColor: AppStyle.secondaryColor,
      hintStyle: Get.textTheme.bodyMedium!.copyWith(color: AppStyle.secondaryColor),
      focusedBorder: InputBorder.none,
      enabledBorder: InputBorder.none,
      border: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      labelStyle: Get.theme.textTheme.bodySmall!.copyWith(color: AppStyle.blackTextColor,)
    );
  }


  static InputDecorationTheme labelThemeDecoration() {
    return InputDecorationTheme(
      focusColor: AppStyle.secondaryColor,
      errorStyle: TextStyle(height: 0, color: AppStyle.redColor),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      hintStyle: TextStyle(fontSize: 15, color: AppStyle.secondaryColor),
      labelStyle: Get.theme.textTheme.bodySmall!.copyWith(color: AppStyle.blackTextColor,),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.redColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.redColor),
      ),
    );
  }

  static InputDecorationTheme dropDownDecoration() {
    return InputDecorationTheme(
      focusColor: AppStyle.secondaryColor,
      errorStyle: TextStyle(height: 0, color: AppStyle.redColor),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      hintStyle: TextStyle(fontSize: 15, color: AppStyle.secondaryColor),
      labelStyle: Get.theme.textTheme.bodySmall!.copyWith(color: AppStyle.blackTextColor,),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.redColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppStyle.redColor),
      ),
    );
  }

}
