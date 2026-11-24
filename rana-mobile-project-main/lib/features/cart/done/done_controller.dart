

import 'package:get/get.dart';

class DoneController extends GetxController{
  late String statusType;
  late String lottiePath;
  late String title;
  late String body;
  late bool success;

  @override
  void onInit() {
    statusType = Get.arguments['status'];
    body = Get.arguments['body'];
    if(statusType=='order_payment_done'){
      success= true;
      title ='Payment Success'.tr;
      lottiePath = 'assets/lottie/success_lottie.json';
    }
    if(statusType=='order_payment_failed'){
      success= false;
      title ='Payment Failure'.tr;
      lottiePath = 'assets/lottie/faild_lottie.json';
    }
    super.onInit();
  }
}