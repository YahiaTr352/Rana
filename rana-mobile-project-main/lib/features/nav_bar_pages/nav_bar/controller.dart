import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/localization.dart';
import 'package:rana/core/constants/role.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/controllers/global_controller.dart';
import 'package:rana/core/models/app/currency_model.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/loading.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/nav_bar_pages/home/controllers/home_controller.dart';
import '../../../core/controllers/notification_controller.dart';
import '../../cart/cart/cart_page.dart';
import '../home/home_page.dart';
import '../../profile/account/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import '../../profile/wishlist/wishlist_page.dart';
import '../flash/flash_deal_page.dart';

class NavBarController extends GetxController {
  AppController appController = Get.find();
  DataController dataController = Get.find();
  GlobalController globalController = Get.find();
  NotificationController notificationController = Get.find();

  var scaffoldKey = GlobalKey<ScaffoldState>();

  String chosenLanguage ='';
  String chosenCurrency ='';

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
    selectedIndex =0;
    if(!isUserGuest()){
      changeLanguage(context);
    }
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

  Rx<int> _selectedIndex = 0.obs;
  int get selectedIndex => this._selectedIndex.value;
  int taps = 0;

  set selectedIndex(int value) {
    this._selectedIndex.value = value;
  }

  refreshLanguageList(){
    languages = [
      'German'.tr,
      'Arabic'.tr,
      'English'.tr,
    ];
  }

  Map<int, Widget> get pages => {
        0: HomePage(),
        1: WishListPage(),
        2: CartPage(),
        3: FlashDealPage(),
        4: ProfilePage(),
      };

  bottomNavigationOnChange(BuildContext context,int index){
    if((index==1||index==2)&&appController.role==Role.guest){
      appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
    }else if(index==4&&appController.role==Role.guest){
      Nav.offAll(Pages.login);
    }else{
      selectedIndex = index;
    }
  }

  void openDrawer(){
    scaffoldKey.currentState!.openDrawer();
  }

  void closeDrawer(){
    scaffoldKey.currentState!.openEndDrawer();
  }

  logOut(context)async {
    Loading.overlayLoading();
    ResponseModel response;
    response = await dataController.getData(
      url: API.logout,
    );
    if(response.result??false){
      Get.back();
      closeDrawer();
      appController.removeUserData();
      appController.showToast(context, message: response.message,status: ToastStatus.success);
      Nav.offAll(Pages.login);
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  bool isUserGuest(){
    if(appController.role==Role.guest) return true;
    return false;
  }

  closeApp(BuildContext context) {
    if (taps == 1) {
      SystemNavigator.pop();
    }
    Fluttertoast.showToast(
      msg: 'Press twice to exist'.tr,
      toastLength: Toast.LENGTH_SHORT,
      fontSize: 12,
    );
    taps++;

    Future.delayed(const Duration(milliseconds: 500), () {
      taps = 0;
    });
  }

  onSelectCurrency(CurrencyModel currency,BuildContext context){
    Get.back();
    appController.setSelectedCurrency(currency);
    selectedIndex =0;
    try{
      HomePageController controller = Get.find();
      controller.initialApis();
    }catch(e){

    }
  }

  void initialNotification() async{
    await notificationController.initNotifications();
  }

  @override
  void onInit() {
    super.onInit();
    initialNotification();
    globalController.loadCountersData();
    chosenLanguage = appController.getAppLanguageLabel();
  }
}
