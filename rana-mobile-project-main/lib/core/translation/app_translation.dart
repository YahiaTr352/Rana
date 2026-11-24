import 'package:get/get.dart';

import 'ar.dart';
import 'en.dart';
import 'de.dart';

class AppTranslation implements Translations{

  @override
  Map<String, Map<String, String>> get keys => {
    "en": en,
    "ar": ar,
    "de": de,
  };

}