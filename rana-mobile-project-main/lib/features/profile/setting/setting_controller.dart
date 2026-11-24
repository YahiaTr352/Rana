//
// import 'package:get/get.dart';
// import 'package:rana/core/controllers/app_controller.dart';
// import 'package:rana/core/controllers/data_controller.dart';
//
// class SettingController extends GetxController{
//   AppController appController = Get.find();
//   DataController dataController = Get.find();
//
//   // late String chosenLanguage;
//   // late String chosenCurrency;
//
//   String chosenLanguage ='';
//   String chosenCurrency ='';
//
//   List<String> languages = [
//     'German'.tr,
//     'Arabic'.tr,
//     'English'.tr,
//   ];
//
//   List<String> currencies = [
//     '€',
//     '\$',
//   ];
//
//   onSelectCurrency(String currency){
//     chosenCurrency = currency;
//   }
//
//   onSelectLanguage(String language){
//     chosenLanguage = language;
//     appController.updateLocale();
//     // if(!appController.isGuestUser()){
//     //   navBarController.changeLanguage(context);
//     // }
//   }
//
//   // changeLanguage(context)async {
//   //   Loading.overlayLoading();
//   //   ResponseModel response;
//   //   response = await dataController.getData(
//   //       url: API.changeLanguage,
//   //       param: {
//   //         'language': appController.isArabic?'ar':'en'
//   //       }
//   //   );
//   //   if(response.result??false){
//   //     Get.back();
//   //     closeDrawer();
//   //     appController.showToast(context, message: response.message,status: ToastStatus.success);
//   //   }else{
//   //     Get.back();
//   //     appController.showToast(context, message: response.message);
//   //   }
//   // }
//
//   changeSettings(){
//
//   }
//
//
//   @override
//   void onInit() {
//     super.onInit();
//   }
// }