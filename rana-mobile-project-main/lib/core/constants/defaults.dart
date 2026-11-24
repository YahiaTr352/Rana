import 'package:rana/core/constants/role.dart';
import 'package:flutter/services.dart';
import 'package:rana/core/style/style.dart';
import 'localization.dart';

abstract class Default {
  static const AppLocalization defaultLocale = AppLocalization.En;

  static const Role defaultRole = Role.guest;

  static const String appTitle = 'Rana Secret';

  static const String anonymousUserImage = 'https://st3.depositphotos.com/4111759/13425/v/600/depositphotos_134255710-stock-illustration-avatar-vector-male-profile-gray.jpg';


  static preferredOrientation() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  static lightStatusBar() => AppStyle.lightStatusBar();
  static darkStatusBar() => AppStyle.darkStatusBar();
}
