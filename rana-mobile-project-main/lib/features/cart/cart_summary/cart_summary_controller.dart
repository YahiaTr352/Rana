import 'package:flutter/material.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/features/cart/cart/cart_controller.dart';
import 'package:rana/features/cart/cart_summary/models/cart_summery_model.dart';
import 'package:get/get.dart';
import 'package:rana/features/cart/stripe_payment/stripe_payment.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';

class CartSummaryController extends GetxController{

  DataController dataController = Get.find();
  AppController appController = Get.find();
  NavBarController navBarController = Get.find();

  late RxList<String> paymentMethods= RxList([]);
  RxString _paymentMethodSelected = ''.obs;
  get paymentMethodSelected => this._paymentMethodSelected.value;
  set paymentMethodSelected(value) => this._paymentMethodSelected.value = value;

  late CartSummeryModel summary;
  RxBool _summeryLoading = false.obs;
  get summeryLoading => this._summeryLoading.value;
  set summeryLoading(value) => this._summeryLoading.value = value;

  late List<String> shipmentMethods;

  paymentMethodOnTap(String val){
    paymentMethodSelected = val;
  }

  void loadCartSummaryData() async {
    summeryLoading =true;
    ResponseModel response;
    response = await dataController.getData(url: API.cartSummeryApi);
    if(response.result??false){
      summary = CartSummeryModel.fromJson(response.data);
      summeryLoading =false;
    }else{
      summeryLoading =false;
    }
  }

  confirmPayment(context) async {
    ResponseModel response;
    response = await dataController.postData(
      url: API.paymentApi,
      body: {
        "payment_option" : 'Stripe'
      }
    );
    if(response.result??false){
      Get.back();
      CartController controller = Get.find();
      controller.loadCartData(context);
      controller.cartProductsPrice=0.0;

      Get.to(()=> StripePayment(isFromCart: true),arguments: {'url': response.data['payment_url']});
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
      Navigator.of(context).popUntil((route) => route.isFirst);
      CartController controller = Get.put(CartController());
      controller.loadCartData(context);
      controller.cartProductsPrice=0.0;

      navBarController.selectedIndex=4;
      Nav.to(Pages.orders);
    }
  }


  @override
  void onInit() {
    paymentMethods.value =['Stripe'];
    paymentMethodSelected= paymentMethods[0];
    shipmentMethods =['Home Delivery (Delivery)'.tr];
    loadCartSummaryData();
    super.onInit();
  }
}