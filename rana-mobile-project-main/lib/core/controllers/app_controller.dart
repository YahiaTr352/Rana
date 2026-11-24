import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:rana/core/models/app/currency_model.dart';
import 'package:rana/core/models/app/user.dart';
import 'package:rana/main.dart';
import '../constants/defaults.dart';
import '../constants/enum.dart';
import '../constants/localization.dart';
import '../constants/role.dart';
import '../constants/storages_names.dart';
import '../utils/connectivity.dart';
import '../widgets/toast.dart';

class AppController extends GetxService {
  GetStorage box = GetStorage(StoragesNames.app);

  FToast fToast = FToast();

  late Role role = Default.defaultRole;
  late UserModel user;
  String token = '';

  Rx<AppLocalization> _locale = Default.defaultLocale.obs;
  AppLocalization get locale => this._locale.value;
  set locale(AppLocalization value) => this._locale.value = value;

  updateLocale(String language) {
    var localization = getAppLanguageSymbol(language);
    if (localization == AppLocalization.Ar) {
      Get.updateLocale(AppLocalization.Ar.locale);
      setLocale(AppLocalization.Ar);
    } else if (localization == AppLocalization.En) {
      Get.updateLocale(AppLocalization.En.locale);
      setLocale(AppLocalization.En);
    } else {
      Get.updateLocale(AppLocalization.De.locale);
      setLocale(AppLocalization.De);
    }
  }

  String getAppLanguageLabel(){
    if (locale == AppLocalization.Ar) {
      return 'Arabic'.tr;
    } else if (locale == AppLocalization.En) {
      return 'English'.tr;
    } else  {
      return 'German'.tr;
    }
  }

  AppLocalization getAppLanguageSymbol(String language){
    if (language == 'Arabic') {
      return AppLocalization.Ar;
    } else if (language == 'English') {
      return AppLocalization.En;
    } else {
      return AppLocalization.De;
    }
  }

  AppLocalization getAppLanguageFromLanguageSymbol(String language){
    if (language == 'ar') {
      return AppLocalization.Ar;
    } else if (language == 'en') {
      return AppLocalization.En;
    } else {
      return AppLocalization.De;
    }
  }

  bool get isEnglish => locale == AppLocalization.En;
  bool get isArabic => locale == AppLocalization.Ar;

  RxBool _connectivity = false.obs;
  bool get connectivity => this._connectivity.value;
  set connectivity(value) => this._connectivity.value = value;
  bool firstConnectivityTest = true;

  Future<bool> internetChecker() async {
    await Future.delayed(Duration(seconds: 2));
    bool checker = await MyConnectivity.check;
    print('checker $checker');
    if (checker&&!connectivity) {
      if(firstConnectivityTest){
        firstConnectivityTest= false;
      }else{
        showToast(Get.context!, message: 'Your internet connection has been restored'.tr,status: ToastStatus.success);
      }
      connectivity=!connectivity;
    }else if(!checker){
      print('home in else if //////////////');
      if(firstConnectivityTest){
        firstConnectivityTest= false;
      }
      connectivity = false;
      showToast(Get.context!, message: 'No Internet, Please check your connection'.tr,status: ToastStatus.warning);
    }

    // if (checker) {
    //   if (!connectivity) {
    //     connectivity = true;
    //   }
    // } else if (connectivity) {
    //   connectivity = false;
    //   showToast(Get.context!, message: 'No Internet, Please check your connection'.tr);
    // }
    return connectivity;
  }

  @override
  void onInit() {
    //TODO:
    // internetChecker();
    super.onInit();
  }

  loadUserData() async {
    await box.initStorage;
    getSelectedCurrency();
    if (box.hasData('locale')) {
      print('in if ////');
      locale = AppEnum.getLocaleFromName(box.read('locale'));
      if (locale != Default.defaultLocale) {
        Get.updateLocale(locale.locale);
        setLocale(locale);
      }
    }else{
      print('in else ////');
      locale = getAppLanguageFromLanguageSymbol(deviceLang?.languageCode??'en');
      Get.updateLocale(deviceLang??Locale('en', 'UK'));
    }
    if (box.hasData('token') && box.read('token') != '') {
      this.token = box.read('token');
    }
    if (box.hasData('user')) {
      this.user = UserModel.fromJson(box.read('user'));
    }
    role = AppEnum.getRoleFromName(box.read('role'));
  }

  removeUserData() async {
    await box.initStorage;
    if (box.hasData('token') && box.read('token') != '') {
      box.remove('token');
    }
    if (box.hasData('user')) {
      box.remove('user');
    }
    if (box.hasData('role')) {
      box.remove('role');
    }
    if (box.hasData('currency_exchange')) {
      box.remove('currency_exchange');
    }
    if (box.hasData('currencies')) {
      box.remove('currencies');
    }
  }

  setUserData({
    required String token,
    required Role role,
    required UserModel user,
  }) {
    setToken(token);
    setRole(role);
    setUser(user);
  }

  logData() {
    log('locale: $locale');
    log('token: $token');
    log('role: $role');
  }

  setRole(Role role) {
    box.write('role', role.name);
    this.role = role;
  }

  setLocale(AppLocalization locale) {
    box.write('locale', locale.value);
    this.locale = locale;
  }

  setToken(String token) {
    box.write('token', token);
    this.token = token;
  }

  setUser(UserModel user) {
    box.write('user', user.toJson());
    this.user = user;
  }

  bool isGuestUser(){
    return role==Role.guest;
  }

  //############ TOAST ###############
  showToast(BuildContext context,
      {String? title,
        required String message,
        ToastStatus status = ToastStatus.fail}) {
    fToast.init(Get.overlayContext!);
    try {
      fToast.removeCustomToast();
    } catch (_) {}
    FocusManager.instance.primaryFocus?.unfocus();
    if (title == null) {
      if (status == ToastStatus.success)
        title = 'Success'.tr;
      else if (status == ToastStatus.warning)
        title = 'Warning'.tr;
      else
        title = 'Failure'.tr;
    }
    fToast.showToast(
      child: AppToast(
        title: title,
        message: message,
        locale: this.locale,
        status: status,
      ),
      toastDuration: 2.seconds,
    );
  }


  ///app currency
  List<CurrencyModel> currencies =<CurrencyModel>[];
  late CurrencyModel selectedCurrency;
  late double defaultCurrencyExchange;


  setDefaultCurrencyExchange(double currencyExchange) {
    box.write('currency_exchange', currencyExchange.toString());
    this.defaultCurrencyExchange = currencyExchange;
  }

  getDefaultCurrencyExchange() {
    String? exchange= box.read('currency_exchange');
    print('getDefaultCurrencyExchange ////// ${exchange}');

    if(exchange!=null){
      this.defaultCurrencyExchange = double.tryParse(exchange)!;
    }else{
      this.defaultCurrencyExchange = selectedCurrency.exchangeRate;
    }
  }


  setSelectedCurrency(CurrencyModel currency) {
    print(currency.toJson());
    box.write('currencies', currency.toJson());
    this.selectedCurrency = currency;
  }

  getSelectedCurrency(){
    final currency = box.read('currencies');
    print('/////selected currency//// ${currency}');
    if(currency==null){
      var defaultCurrency = {
        "name":"Euro",
        "code":"EUR",
        "symbol":"\u20ac",
        "exchange_rate": 0.85,
        "default": true
      };
      selectedCurrency = CurrencyModel.fromJson(defaultCurrency);
    }else{
      selectedCurrency = CurrencyModel.fromJson(currency);
    }
    getDefaultCurrencyExchange();
  }


  String getPriceAfterCurrency(double price){
    return (price*selectedCurrency.exchangeRate/defaultCurrencyExchange).toStringAsFixed(2)+
        selectedCurrency.symbol;
  }

  double getPriceAfterCurrencyValue(double price){
    return (price*selectedCurrency.exchangeRate/defaultCurrencyExchange);
  }

}
