import 'package:rana/core/controllers/notification_controller.dart';
import 'package:rana/core/translation/app_translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:upgrader/upgrader.dart';
import 'core/constants/defaults.dart';
import 'core/constants/localization.dart';
import 'core/controllers/app_controller.dart';
import 'core/controllers/data_controller.dart';
import 'core/routes.dart';
import 'core/style/style.dart';
import 'features/splash_screen/index.dart';
import 'core/utils/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

Locale? deviceLang;

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Default.preferredOrientation();
    Default.lightStatusBar();
    final AppController appController = Get.put(AppController());
    Get.put(DataController());
    Get.put(NotificationController());
    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: Default.appTitle,
        theme: AppStyle.lightTheme(appController.locale),
        themeMode: ThemeMode.light,
        translations: AppTranslation(),
        localizationsDelegates:[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        localeResolutionCallback: (deviceLocale, supportedLocales) {
          for (var locale in supportedLocales) {
            if (locale.languageCode == deviceLocale!.languageCode) {
              deviceLang = locale;
              return deviceLocale;
            }
          }
          return Locale('en', 'UK');
        },
        supportedLocales: <Locale>[
          Locale('en', 'UK'),
          Locale('de', 'DE'),
          Locale('ar', 'AE'),
        ],
        initialRoute: '/',
        unknownRoute: AppRouting.unknownRoute,
        getPages: AppRouting.routes(),
        home:SplashScreen(),
      ),
    );
  }
}
