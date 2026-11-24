import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/toast.dart';
import '../../../core/constants/enum.dart';
import '../../../core/controllers/app_controller.dart';

class SignUpPageController extends GetxController {
  AppController appController = Get.find();
  DataController dataController = Get.find();

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  TextEditingController firstName = TextEditingController();
  TextEditingController lastName = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController passwordConfirm = TextEditingController();

  bool acceptTermsAndConditions = false;

  //========= Post Variable =============
  String emailPost = "email_or_phone";
  String passwordPost = 'password';

  //========= Validator Variable =============
  Rx<String> _firstNameError = ''.obs;
  String get firstNameError => this._firstNameError.value;
  set firstNameError(String value) => this._firstNameError.value = value;

  Rx<String> _lastNameError = ''.obs;
  String get lastNameError => this._lastNameError.value;
  set lastNameError(String value) => this._lastNameError.value = value;

  Rx<String> _emailError = ''.obs;
  String get emailError => this._emailError.value;
  set emailError(String value) => this._emailError.value = value;

  Rx<String> _passwordError = ''.obs;
  String get passwordError => this._passwordError.value;
  set passwordError(String value) => this._passwordError.value = value;

  Rx<String> _confirmPasswordError = ''.obs;
  String get confirmPasswordError => this._confirmPasswordError.value;
  set confirmPasswordError(String value) => this._confirmPasswordError.value = value;

  //========= Password =============
  Rx<bool> _isPasswordHidden = true.obs;
  bool get isPasswordHidden => this._isPasswordHidden.value;
  set isPasswordHidden(bool value) => this._isPasswordHidden.value = value;

  Rx<bool> _isConfirmPasswordHidden = true.obs;
  bool get isConfirmPasswordHidden => this._isConfirmPasswordHidden.value;
  set isConfirmPasswordHidden(bool value) => this._isConfirmPasswordHidden.value = value;

  bool get isPasswordMatch => password.text == passwordConfirm.text;

  //########### Register ###########

  signUp(context) async {
    // if(!validateForm(context)) return;
    if(formKey.currentState!.validate()){
      if(acceptTermsAndConditions==false){
        Get.back();
        appController.showToast(context, message: 'Please Accept the terms and conditions to Continue'.tr);
        return;
      }
      ResponseModel response;
      response = await dataController.postData(
        url: API.signUp,
        body: {
          'first_name': firstName.text,
          'last_name': lastName.text,
          emailPost: email.text,
          passwordPost: password.text,
          "passowrd_confirmation": passwordConfirm.text,
          "register_by": "email",
        },
      );
      if(response.result??false){
        Get.back();
        appController.showToast(Get.context!, message: response.message!,status: ToastStatus.success);
        Nav.to(
          Pages.verify,
          arguments: {
            'verifyType': VerifyType.SignUp,
            'email': email.text,
          },
        );
        resetFields();
      }else{
        Get.back();
        if(response.code!=ErrorCode.NO_INTERNET)
          GetValidationErrors(response);
        else
          appController.showToast(Get.context!, message: response.message!,status: ToastStatus.fail);
      }
    }else{
      Get.back();
    }

  }

  GetValidationErrors(ResponseModel response){
    response.message[emailPost]!=null?emailError = response.message[emailPost][0]: emailError='';
    response.message[passwordPost]!=null?passwordError = response.message[passwordPost][0]: passwordError='';
    response.message['first_name']!=null?firstNameError = response.message['first_name'][0]: firstNameError='';
    response.message['last_name']!=null?lastNameError = response.message['last_name'][0]: lastNameError='';
    confirmPasswordError = '';
  }

  navToLogin() {
    Nav.replacement(Pages.login);
  }

  // bool validateForm(context){
  //   if(email.text.isEmpty||password.text.isEmpty||firstName.text.isEmpty||lastName.text.isEmpty||passwordConfirm.text.isEmpty){
  //     Get.back();
  //     emailError = Validator.notNullValidation(email.text)??'';
  //     firstNameError = Validator.notNullValidation(firstName.text)??'';
  //     lastNameError = Validator.notNullValidation(lastName.text)??'';
  //     passwordError = Validator.notNullValidation(password.text)??'';
  //     confirmPasswordError = Validator.notNullValidation(passwordConfirm.text)??'';
  //     return false;
  //   }else if(!Validator.checkIfPasswordAndConfirmEqual(password.text,passwordConfirm.text)){
  //     Get.back();
  //     passwordError = Validator.passwordAndConfirmEqual(password.text,passwordConfirm.text);
  //     emailError = '';
  //     firstNameError = '';
  //     lastNameError = '';
  //     confirmPasswordError = '';
  //     return false;
  //   }else if(!Validator.checkIfEmailValid(email.text)){
  //     Get.back();
  //     emailError = Validator.emailValidation(email.text);
  //     firstNameError = '';
  //     lastNameError = '';
  //     passwordError = '';
  //     confirmPasswordError = '';
  //     return false;
  //   } else if(acceptTermsAndConditions==false){
  //     Get.back();
  //     emailError = '';
  //     firstNameError = '';
  //     lastNameError = '';
  //     passwordError = '';
  //     confirmPasswordError = '';
  //     appController.showToast(context, message: 'Please Accept the terms and conditions to Continue'.tr);
  //     return false;
  //   }
  //   return true;
  // }

  resetFields(){
    firstName.clear();
    lastName.clear();
    email.clear();
    password.clear();
    passwordConfirm.clear();
  }

  //########### Nav ################

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    firstName.dispose();
    lastName.dispose();
    email.dispose();
    password.dispose();
    passwordConfirm.dispose();
    super.onClose();
  }
}
