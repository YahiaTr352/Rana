

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/controllers/global_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/toast.dart';

import 'models/cart_model.dart';

class CartController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();
  GlobalController globalController = Get.find();

  RxList<CartModel> cartList = RxList([]);
  RxBool _cartLoading = false.obs;
  get cartLoading => this._cartLoading.value;
  set cartLoading(value) => this._cartLoading.value = value;

  RxDouble _cartProductsPrice = 0.0.obs;
  get cartProductsPrice => this._cartProductsPrice.value;
  set cartProductsPrice(value) => this._cartProductsPrice.value = value;


  @override
  void onInit() {
    loadCartData(Get.context!);
    super.onInit();
  }

  void loadCartData(BuildContext context) async {
    cartList.value = [];
    cartLoading =true;
    ResponseModel response;
    response = await dataController.postData(url: API.cartApi,body: {});
    if(response.result??false){
      if((response.data[0] as List<dynamic>).isNotEmpty){
        response.data[0][0]['cart_items'].forEach((element) => cartList.add(CartModel.fromJson(element)));
        globalController.counters.cartItemCount = cartList.length;
        calcCartProductsPrices();
        cartLoading =false;
      } else{
        globalController.counters.cartItemCount = 0;
        cartLoading =false;
      }
    }else{
      cartLoading =false;
      appController.showToast(context, message: response.message);
    }
  }

  void calcCartProductsPrices() async {
    cartProductsPrice=0.0;
    for(int i=0;i< cartList.length;i++){
      cartProductsPrice += (cartList[i].quantity*cartList[i].price);
    }
  }


  increment(RxInt count,int upperLimit,double price){
    if(count.value< upperLimit) {
      count.value++;
      cartProductsPrice+=price;
    }else{
      appController.showToast(Get.context!, message: 'you can\'t add more than this limit'.tr,status: ToastStatus.warning);
    }
  }

  decrement(RxInt count,double price){
    if(count.value>1){
      count.value--;
      cartProductsPrice-=price;
    }
  }

  RxBool deleteLoading = false.obs;

  deleteCartItem(CartModel productModel,int index,double productPrice) async {
    deleteLoading.value= true;
    productModel.deleteLoading.value=true;
    ResponseModel response;
    response = await dataController.deleteData(url: API.cartApi+'/${productModel.id}');
    if(response.result??false) {
      deleteLoading.value= false;
      productModel.deleteLoading.value=false;
      cartList.removeAt(index);
      globalController.counters.cartItemCount--;
      cartProductsPrice-=productPrice;
      appController.showToast(Get.context!, message: response.message,status: ToastStatus.success);
    }else{
      deleteLoading.value= false;
      productModel.deleteLoading.value=false;
      appController.showToast(Get.context!, message: response.message);
    }
  }

  changeCartQuantity() async {
    for(int i=0;i<cartList.length;i++){
      if(cartList[i].quantity!=cartList[i].count.value){
        changeCartItemQuantity(cartList[i].id,cartList[i].count.value,cartList[i].variation);
      }
    }
  }

  changeCartItemQuantity(int cartId,int quantity,String? variate) async {
    await dataController.postData(
        url: API.changeCartItemQuantityApi,
        body: {
          "id": cartId,
          "quantity": quantity,
          "variate": variate
        }
    );
  }

  navigationToShipment(){
    changeCartQuantity();
    if(!cartLoading&&cartProductsPrice!=0){
      Nav.to(Pages.shipment,arguments: {'price': cartProductsPrice.toString()});
    }else if(cartProductsPrice==0){
      appController.showToast(Get.context!, message: 'Please add product to cart'.tr,status: ToastStatus.warning);
    }
  }

  TextEditingController couponCodeController = TextEditingController();

  RxBool _applyCouponLoading = false.obs;
  get applyCouponLoading => this._applyCouponLoading.value;
  set applyCouponLoading(value) => this._applyCouponLoading.value = value;

  void applyCoupon() async {
    if(couponCodeController.text.isEmpty){
      appController.showToast(Get.context!, message: 'Please enter coupon first'.tr,status: ToastStatus.warning);
      return;
    }
    applyCouponLoading = true;
    ResponseModel response;
    response = await dataController.postData(
      url: API.couponApplyApi,
      body: {
        "coupon_code": couponCodeController.text
      },
    );
    print('response is ${response.data}');
    if(response.result??false){
      applyCouponLoading = false;
      couponCodeController.clear();
      appController.showToast(Get.context!, message: response.message,status: ToastStatus.success);
    }else {
      applyCouponLoading = false;
      appController.showToast(Get.context!, message: response.message);
    }
  }


}