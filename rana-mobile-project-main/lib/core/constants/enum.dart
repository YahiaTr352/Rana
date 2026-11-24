import 'package:rana/core/style/inputs.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'defaults.dart';
import 'localization.dart';
import 'role.dart';

abstract class AppEnum {
  static AppLocalization getLocaleFromName(String? s) {
    if (s != null)
      for (AppLocalization locale in AppLocalization.values) {
        if (locale.value == s) return locale;
      }
    return Default.defaultLocale;
  }

  static Role getRoleFromName(String? s) {
    if (s != null)
      for (Role role in Role.values) {
        if (role.name == s) {
          return role;
        }
      }
    return Default.defaultRole;
  }
}

enum FieldTypeEnum {
  MainTheme,
  BorderLess,
  LabelTheme;

  InputDecorationTheme getTextFieldDecoration() {
    switch (this) {
      case MainTheme:
        return AppInputFieldThemes.mainThemeDecoration();
      case BorderLess:
        return AppInputFieldThemes.borderLessDecoration();
      case LabelTheme:
        return AppInputFieldThemes.labelThemeDecoration();
    }
  }
}

enum VerifyType { ForgetPassword, SignUp, LoginVerify }


enum NavPageType {
  MostPopular,
  BestOffers,
  LastAds,
  BestCar,
  BestHouse,
  BestSeller,
}

enum SortType {
  price_low_to_high,
  price_high_to_low,
  creation_date_old_to_new,
  creation_date_new_to_old,
  top_rating
}

extension SortByExt on SortType {
  String get value {
    switch (this) {
      case SortType.price_high_to_low:
        return 'Price (high to low)'.tr;
      case SortType.price_low_to_high:
        return 'Price (low to high)'.tr;
      case SortType.creation_date_old_to_new:
        return 'Created at Old to New'.tr;
      case SortType.creation_date_new_to_old:
        return 'Created at New to Old'.tr;
      case SortType.top_rating:
        return 'Top Rated'.tr;
      default:
        return 'Top Rated'.tr;
    }
  }
}

enum OfferType { Offer, Ads }
