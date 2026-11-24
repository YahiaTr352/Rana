
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/role.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/app/currency_model.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/features/profile/account/models/counters_model.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/address/models/country_model.dart';

class GlobalController extends GetxController{
  CountersModel counters = CountersModel();
  DataController dataController = Get.find();
  AppController appController = Get.find();

  RxBool _countersLoading = false.obs;
  get countersLoading => this._countersLoading.value;
  set countersLoading(value) => this._countersLoading.value = value;


  void loadCountersData() async {
    if(appController.role==Role.guest){
      print('guest counter');
      return;
    }
    countersLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.profileCounters,
    );
    if(response.result??false){
      counters = CountersModel.fromJson(response.data);
      countersLoading =false;
    }
  }

  RxBool _currenciesLoading = false.obs;
  get currenciesLoading => this._currenciesLoading.value;
  set currenciesLoading(value) => this._currenciesLoading.value = value;

  getAppCurrencies() async {
    countersLoading = true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.currenciesData,
    );
    if(response.success){
      List<CurrencyModel> list =[];
      response.data.forEach((e){
        CurrencyModel c =CurrencyModel.fromJson(e);
        list.add(c);
        if(c.currencyDefault)
          appController.setDefaultCurrencyExchange(c.exchangeRate);
      });
      appController.currencies = list;
      countersLoading = false;
    }else{
      appController.getDefaultCurrencyExchange();
      countersLoading = false;
    }
  }

  @override
  void onInit() {
    loadCountersData();
    getAppCurrencies();
    super.onInit();
  }

}