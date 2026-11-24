import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/widgets/toast.dart';
import '../../../core/constants/enum.dart';
import '../../../core/routes.dart';

class CodeVerificationPageController extends GetxController {
  DataController dataController = Get.find();
  AppController appController = Get.find();

  String email = '';
  late VerifyType verifyType;
  TextEditingController pinCode = TextEditingController();

  GlobalKey<FormState> formKey = GlobalKey<FormState>();


  RxString _time = ''.obs;
  String get time => this._time.value;
  set time(value) => this._time.value = value;

  Rx<bool> _resendLoading = false.obs;
  bool get resendLoading => _resendLoading.value;
  set resendLoading(bool value) => _resendLoading.value = value;


  bool _timerBreaker = false;
  timerBreaker() async {
    _timerBreaker = true;
    await Future.delayed(1.seconds);
    _timerBreaker = false;
  }


  timer(Duration d) async {
    time = d.toString().substring(2, 7);
    await timerBreaker();
    while (d.inSeconds > 0 && !_timerBreaker) {
      await Future.delayed(1.seconds);
      d = (d.inSeconds - 1).seconds;
      time = d.toString().substring(2, 7);
    }
    time = '';
  }

  verifyCode(context)async {
    if(formKey.currentState!.validate()){
      if(verifyType==VerifyType.LoginVerify||verifyType==VerifyType.SignUp){
        signInConfirmAccount(context);
      }else{
        Nav.replacement(Pages.resetPassword,arguments: {'code': pinCode.text,'email': email});
      }
    }
  }

  resendCode(context) async {
    if (time.isNotEmpty || resendLoading) return;
    resendLoading = true;
    timer(120.seconds);
    ResponseModel response;
    response = await dataController.postData(
      url: API.forgetPasswordResendCode,
      body: {
        'email_or_phone': email,
        'verify_by': 'email'
      },
    );
    if (response.result??false) {
      resetField();
      appController.showToast(context, message: response.message!,status: ToastStatus.success);
    } else {
      appController.showToast(context, message: response.message!,);
    }
    resendLoading = false;
  }

  signInConfirmAccount(BuildContext context) async {
    ResponseModel response;
    response = await dataController.postData(
      url: API.signInConfirmCode,
      body: {
        'email': email,
        'verification_code': pinCode.text
      },
    );
    if(response.result??false){
      Get.back();
      appController.showToast(context, message: response.message!,status: ToastStatus.success);
      Nav.offAll(Pages.login,);
    }else{
      Get.back();
      appController.showToast(context, message: response.message!);
    }
  }

  navigateToLogin(){
   Nav.offAll(Pages.login);
  }

  resetField(){
    pinCode.clear();
  }

  @override
  void onInit() {
    if (Get.arguments != null) {
      email = Get.arguments['email'];
      verifyType = Get.arguments['verifyType'];
      if(verifyType== VerifyType.LoginVerify){
        resendCode(Get.context);
      }
    }
    timer(10.seconds);
    super.onInit();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
