import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/enum.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/controllers/notification_controller.dart';
import 'package:rana/core/models/app/user.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/widgets/toast.dart';
import '../../../core/constants/role.dart';
import '../../../core/controllers/app_controller.dart';

class LoginPageController extends GetxController {
  AppController appController = Get.find();
  DataController dataController = Get.find();
  NotificationController notificationController = Get.find();

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  Rx<bool> _isPasswordHidden = true.obs;
  bool get isPasswordHidden => this._isPasswordHidden.value;
  set isPasswordHidden(bool value) => this._isPasswordHidden.value = value;

  Rx<String> _emailError = ''.obs;
  String get emailError => this._emailError.value;
  set emailError(String value) => this._emailError.value = value;

  Rx<String> _passwordError = ''.obs;
  String get passwordError => this._passwordError.value;
  set passwordError(String value) => this._passwordError.value = value;

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();


  login(context) async {
    if(email.text.isEmpty||password.text.isEmpty){
      Get.back();
      email.text.isEmpty?emailError = 'This Filed is required'.tr:null;
      password.text.isEmpty?passwordError = 'This Filed is required'.tr:null;
      return;
    }
    String? fcmToken = await notificationController.fcmToken();
    ResponseModel response;
    response = await dataController.postData(
      url: API.signIn,
      body: {
        'email': email.text,
        'password': password.text,
        'fcm_token': fcmToken
      },
    );
    if(response.result??false){
      appController.setUserData(
        user: UserModel.fromJson(response.data['user']),
        token: response.data['access_token'],
        role: Role.user
      );
      Get.back();
      resetField();
      Nav.offAll(Pages.navBar);
    }else{
      Get.back();
      appController.showToast(context, message: response.message!,status: ToastStatus.fail);
      if(response.data!=null||(response.data['verified']!=null||response.data['verified']==false)){
        Nav.replacement(
          Pages.verify,
          arguments: {
            'verifyType': VerifyType.LoginVerify,
            'email': email.text,
          },
        );
      }
    }
  }

  skip() {
    appController.setRole(Role.guest);
    Nav.offAll(Pages.navBar);
  }

  navToRegister() {
    Nav.to(Pages.signUp);
  }

  resetField(){
    email.clear();
    password.clear();
  }

  @override
  void onInit() {
    super.onInit();
  }

  // @override
  // void onClose() {
  //   email.dispose();
  //   password.dispose();
  //   super.onClose();
  // }
}
