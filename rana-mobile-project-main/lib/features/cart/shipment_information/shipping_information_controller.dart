

import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:get/get.dart';
import 'package:rana/features/cart/cart_summary/cart_summary_page.dart';

import 'models/shipment_method_model.dart';

class ShippingInformationController extends GetxController{

  DataController dataController = Get.find();
  AppController appController = Get.find();
  // late String dhlPrice;
  // late  String dhlExpressPrice;
  List<double> dhlPrices =[];

  List<String> times =[];
  RxBool _timesLoading = false.obs;
  get timesLoading => this._timesLoading.value;
  set timesLoading(value) => this._timesLoading.value = value;


  String? selectedTime;
  DateTime? selectedDate;

  RxString selectedShipmentMethod = ''.obs;
  List<ShipmentMethodModel> shipmentMethods = [];
  RxBool _shipmentMethodLoading = false.obs;
  get shipmentMethodLoading => this._shipmentMethodLoading.value;
  set shipmentMethodLoading(value) => this._shipmentMethodLoading.value = value;
  void loadShipmentMethodsData() async {
    shipmentMethodLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.shipmentTypesApi,
    );
    if(response.success){
      response.data.forEach((element) => shipmentMethods.add(ShipmentMethodModel.fromJson(element)));
      if(checkIfListContainMethod('DHL Express')){
        dhlPrices.add(Get.arguments['dhl_express']);
      }
      if(checkIfListContainMethod('DHL')){
        dhlPrices.add(Get.arguments['dhl']);
      }
      shipmentMethodLoading =false;
    }
  }

  bool checkIfListContainMethod(String methodType){
    for(int i=0;i<shipmentMethods.length;i++){
      if(shipmentMethods[i].name==methodType){
        return true;
      }
    }
    return false;
  }

  shipmentOnTap(String value){
    selectedShipmentMethod.value = value;
  }


  navigateToSummaryPage(context)async{
    ResponseModel response;
    response = await dataController.postData(
      url: API.storeDeliveryInfoApi,
      body: {
        "shipping_type" : selectedShipmentMethod.value,
      }
    );
    if(response.success){
      Get.back();
      Get.to(CartSummaryPage());
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  @override
  void onInit() {
    loadShipmentMethodsData();
    super.onInit();
  }
}