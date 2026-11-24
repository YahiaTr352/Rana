import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/toast.dart';
import '../../../core/constants/enum.dart';

class ForgetPasswordPageController extends GetxController {
  DataController dataController = Get.find();
  AppController appController = Get.find();

  TextEditingController email = TextEditingController();

  Rx<String> _emailError = ''.obs;
  String get emailError => this._emailError.value;
  set emailError(String value) => this._emailError.value = value;

  final formKey = GlobalKey<FormState>();

  forgetPassword() async {
    if(email.text.isEmpty){
      Get.back();
      emailError = 'This Filed is required'.tr;
      return;
    }
    emailError ='';
    ResponseModel response;
    response = await dataController.postData(
      url: API.forgetPasswordRequest,
      body: {
        'email_or_phone': email.text,
        'send_code_by': 'email'
      },
    );
    if(response.result??false){
      Get.back();
      appController.showToast(Get.context!, message: response.message!,status: ToastStatus.success);
      Nav.to(
        Pages.verify,
        arguments: {
          'verifyType': VerifyType.ForgetPassword,
          'email': email.text,
        },
      );
      resetField();
    }else{
      Get.back();
      appController.showToast(Get.context!, message: response.message!,status: ToastStatus.fail);
    }
  }

  resetField(){
    email.clear();
  }

  @override
  void onInit() {
    email.text = Get.arguments[0]['email']??'';
    super.onInit();
  }

  @override
  void onClose() {
    email.dispose();
    super.onClose();
  }
}
