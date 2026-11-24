import 'package:flutter/cupertino.dart';
import 'package:flutter_app_version_checker/flutter_app_version_checker.dart';
import 'package:open_store/open_store.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:upgrader/upgrader.dart';
import 'controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreen createState() => _SplashScreen();
}

class _SplashScreen extends State<SplashScreen> {
  bool update=false;
@override
  void initState() {
    // TODO: implement initState
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await Upgrader.clearSavedSettings();



    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    var packageIn = packageInfo.version;


    print(
        "Upgrader.sharedInstance.willDisplayUpgrade ${Upgrader.sharedInstance.willDisplayUpgrade} $packageIn");


    final _checker = AppVersionChecker();

    _checker.checkUpdate().then((value) {
      print(value.canUpdate); //return true if update is available
      print(value.currentVersion); //return current app version
      print(value.newVersion); //return the new app version
      print(value.appURL); //return the app url
      print(value.errorMessage);
      if (value.canUpdate == true) {
setState(() {
  update=true;
});
      } else
        {
          Get.put(SplashScreenController());

        }
      //return error message if found else it will return null
    });
  });
  }
  @override
  Widget build(BuildContext context) {
    return  update==false?Container(
      color: AppStyle.blackTextColor,
      child: Align(
        alignment: Alignment.center,
        child: Assets.logo.image(width: 250,height: 300),
      ),
    ):UpgradeAlert(
      upgrader: Upgrader(canDismissDialog: false,
      debugDisplayAlways: true,durationUntilAlertAgain: Duration(seconds: 1),
      showLater: false,showReleaseNotes: true,showIgnore: false),
        child:Container(
      color: AppStyle.blackTextColor,
      child: Align(
        alignment: Alignment.center,
        child: Assets.logo.image(width: 250,height: 300),
      ),
    ));
  }
}
