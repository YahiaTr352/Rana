
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/pagination/controller.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/cart/shipment_information/shipping_information_page.dart';
import 'package:rana/features/profile/address/models/address_model.dart';

import '../../../core/controllers/app_controller.dart';

class ShipmentController extends GetxController {

  DataController dataController = Get.find();
  AppController appController = Get.find();


  RxString _selectedValue =''.obs;
  get selectedValue => this._selectedValue.value;
  set selectedValue(value) => this._selectedValue.value = value;


  RxDouble _cartProductsPrice = 0.0.obs;
  get cartProductsPrice => this._cartProductsPrice.value;
  set cartProductsPrice(value) => this._cartProductsPrice.value = value;

  Future<ResponseModel> loadAddressData(int page, CancelToken cancel) async {
    ResponseModel responseModel = await dataController.getData(
      url: API.getAddress,
      param: {
        'page': page
      },
      cancel: cancel,
    );
    return responseModel;
  }

  navigateToAddAddress()async{
    await Nav.to(Pages.addAddress)?.then((value) => value?
    Get.find<PaginationController<AddressModel>>(tag: ControllersTags.cartAddressListTag).refreshData():
    null);
  }

  shipmentOnTap(String addressId){
    selectedValue = addressId;
  }

  processToPayment(context) async {
    if(selectedValue==''){
      Get.back();
      appController.showToast(context, message: "Please Select Address First".tr,status: ToastStatus.warning);
      return;
    }
    ResponseModel response;
    response = await dataController.postData(
        url: API.storeShippingInfoApi,
        body: {
          'address_id': selectedValue
        },
      extraAttribute: 'shipping_cost'
    );
    if(response.success){
      double dhlPrice = double.tryParse(response.extra['dhl'].toString())??0.0;
      double dhlExpressPrice = double.tryParse(response.extra['dhl_express'].toString())??0.0;
      Get.back();
      Get.to(
        ShippingInformationPage(),
        arguments: {
          'dhl': dhlPrice,
          'dhl_express':dhlExpressPrice
        }
      );
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  changeSelectedAddress(AddressModel address){
    if(address.setDefault==1){
      shipmentOnTap(address.id.toString());
    }
  }

  @override
  void onInit() {
    super.onInit();
    cartProductsPrice = double.tryParse(Get.arguments['price'])??0.0;
  }

}