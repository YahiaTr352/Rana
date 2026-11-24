
import 'package:flutter/material.dart';
import 'package:rana/core/style/style.dart';

abstract class AppDropDownInputThemes {

  static InputDecoration dropDownDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF8F8F8),
      focusColor: AppStyle.secondaryColor,
      errorStyle: TextStyle(height: 0, color: AppStyle.redColor),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintText: hint,
      hintStyle: TextStyle(fontSize: 15, color: AppStyle.secondaryColor),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppStyle.secondaryColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppStyle.lightGreyColor),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppStyle.redColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppStyle.redColor),
      ),
    );
  }

}
