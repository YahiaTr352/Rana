import 'package:get/get.dart';
import 'package:rana/core/controllers/global_controller.dart';
import 'package:rana/core/controllers/notification_controller.dart';
import 'package:rana/core/utils/firebase_dynamic_link.dart';
import '../../core/controllers/app_controller.dart';
import '../../core/routes.dart';

class SplashScreenController extends GetxController {
  AppController appController = Get.find();
  // NotificationController notificationController = Get.find();

  loadData() async {
    await appController.loadUserData();
    Get.put(GlobalController());

    FirebaseDynamicLink().initDynamicLinks();
    Nav.replacement(Pages.navBar);
    print('//////apppppp controller //////');
    try{
      print('${appController.token}');
      print('${appController.role.toString()}');
      print('${appController.user.toJson()}');
    }catch(e){

    }
  }

  @override
  void onInit() {
    loadData();
    super.onInit();
  }
}
