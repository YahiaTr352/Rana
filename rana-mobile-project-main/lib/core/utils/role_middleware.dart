import 'package:get/get.dart';

import '../constants/role.dart';
import '../controllers/app_controller.dart';

abstract class RoleMiddleware {
  static bool get guestForbidden {
    AppController appController = Get.find();
    if (appController.role == Role.guest) {
      // TODO: Guest
      return true;
    }
    return false;
  }
}
