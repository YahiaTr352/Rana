import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/toast.dart';
import '../../../core/controllers/app_controller.dart';
import '../../../core/controllers/data_controller.dart';

class ReSetPasswordController extends GetxController {
  DataController dataController = Get.find();
  AppController appController = Get.find();

  TextEditingController password = TextEditingController();
  TextEditingController confirmPassword = TextEditingController();
  late String verifyCode;

  Rx<bool> _isPasswordHidden = true.obs;
  bool get isPasswordHidden => this._isPasswordHidden.value;
  set isPasswordHidden(bool value) => this._isPasswordHidden.value = value;

  Rx<bool> _isConfirmPasswordHidden = true.obs;
  bool get isConfirmPasswordHidden => this._isConfirmPasswordHidden.value;
  set isConfirmPasswordHidden(bool value) =>
      this._isConfirmPasswordHidden.value = value;

  final formKey = GlobalKey<FormState>();


  //========= Validator Variable =============

  String email ='';

  Rx<String> _passwordError = ''.obs;
  String get passwordError => this._passwordError.value;
  set passwordError(String value) => this._passwordError.value = value;

  Rx<String> _confirmPasswordError = ''.obs;
  String get confirmPasswordError => this._confirmPasswordError.value;
  set confirmPasswordError(String value) => this._confirmPasswordError.value = value;

  resetPassword(context) async {
    if(!validateForm()) return;
    ResponseModel response;
    response = await dataController.postData(
      url: API.resetPassword,
      body: {
        'password': password.text,
        'verification_code': verifyCode,
        'email': email
      },
    );
    if(response.result??false){
      appController.showToast(Get.context!, message: response.message,status: ToastStatus.success);
      Get.back();
      Get.back();
      Get.back();
      resetField();
      Nav.replacement(Pages.login);
    }else{
      appController.showToast(context, message: response.message);
    }
    Get.back();
  }

  bool validateForm(){
    if(password.text.isEmpty||confirmPassword.text.isEmpty){
      Get.back();
      passwordError = Validator.notNullValidation(password.text)??'';
      confirmPasswordError = Validator.notNullValidation(confirmPassword.text)??'';
      return false;
    }else if(!Validator.checkIfPasswordAndConfirmEqual(password.text,confirmPassword.text)){
      Get.back();
      passwordError = Validator.passwordAndConfirmEqual(password.text,confirmPassword.text)??'';
      confirmPasswordError = '';
      return false;
    }
    passwordError = '';
    confirmPasswordError = '';
    return true;
  }

  resetField(){
    password.clear();
    confirmPassword.clear();
  }

  @override
  void onInit() {
    super.onInit();
    verifyCode = Get.arguments['code'];
    email = Get.arguments['email'];
  }

  @override
  void onClose() {
    password.dispose();
    confirmPassword.dispose();
    super.onClose();
  }
}
