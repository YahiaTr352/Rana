

import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/localization.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/controllers/global_controller.dart';
import 'package:rana/core/models/app/currency_model.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/loading.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/nav_bar_pages/home/controllers/home_controller.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:rana/features/profile/account/models/counters_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController{
  AppController appController = Get.find();
  DataController dataController = Get.find();
  GlobalController globalController = Get.find();
  NavBarController navBarController = Get.find();
  TextEditingController passwordController = TextEditingController();

  String chosenLanguage ='';

  List<String> languages = [
    'German'.tr,
    'Arabic'.tr,
    'English'.tr,
  ];


  onSelectLanguage(int index,BuildContext context){
    Get.back();
    String language = index==0? 'German': index==1? 'Arabic':'English';
    appController.updateLocale(language);
    refreshLanguageList();
    chosenLanguage = languages[index];
    navBarController.selectedIndex =0;
    if(!navBarController.isUserGuest()){
       changeLanguage(context);
    }
    try{
      HomePageController controller = Get.find();
      controller.initialApis();
    }catch(e){

    }
  }

  onSelectCurrency(CurrencyModel currency,BuildContext context){
    Get.back();
    appController.setSelectedCurrency(currency);
    navBarController.selectedIndex =0;
    try{
      HomePageController controller = Get.find();
      controller.initialApis();
    }catch(e){

    }
  }

  changeLanguage(context)async {
    Loading.overlayLoading();
    ResponseModel response;
    response = await dataController.getData(
        url: API.changeLanguage,
        param: {
          'language': appController.locale == AppLocalization.Ar?'sa':appController.locale.value
        }
    );
    if(response.result??false){
      Get.back();
      appController.showToast(context, message: response.message,status: ToastStatus.success);
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  logOut(context)async {
    Loading.overlayLoading();
    ResponseModel response;
    response = await dataController.getData(
      url: API.logout,
    );
    if(response.result??false){
      Get.back();
      appController.removeUserData();
      appController.showToast(context, message: response.message,status: ToastStatus.success);
      Nav.offAll(Pages.login);
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  Rx<String> _passwordError = ''.obs;
  String get passwordError => this._passwordError.value;
  set passwordError(String value) => this._passwordError.value = value;

  deleteUserAccount(context)async {
    if(passwordController.text.isEmpty){
      passwordError = Validator.notNullValidation(passwordController.text)??'';
      return;
    }else{
      passwordError ='';
    }
    Loading.overlayLoading();
    ResponseModel response;
    response = await dataController.postData(
      url: API.deleteAccount,
      body: {
        'password' : passwordController.text
      }
    );
    if(response.result??false){
      Get.back();
      Get.back();
      appController.removeUserData();
      appController.showToast(context, message: response.message,status: ToastStatus.success);
      Nav.offAll(Pages.login);
    }else{
      Get.back();
      appController.showToast(context, message: response.message??'');
    }
  }

  refreshLanguageList(){
    languages = [
      'German'.tr,
      'Arabic'.tr,
      'English'.tr,
    ];
  }

  @override
  void onInit() {
    super.onInit();
    chosenLanguage = appController.getAppLanguageLabel();
  }

}