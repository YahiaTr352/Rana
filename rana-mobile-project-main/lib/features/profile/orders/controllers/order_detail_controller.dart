import 'package:flutter/material.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/cart/stripe_payment/stripe_payment.dart';
import 'package:rana/features/profile/orders/models/purcahse_detail_model.dart';
import 'package:rana/features/profile/orders/models/purchase_item_model.dart';
import 'package:get/get.dart';

class OrderDetailController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();
  TextEditingController noteController = TextEditingController();
  Rx<String> _noteError = ''.obs;
  String get noteError => this._noteError.value;
  set noteError(String value) => this._noteError.value = value;
  late String id;
  RxBool _isFilterAndClearValid = false.obs;
  get isFilterAndClearValid => this._isFilterAndClearValid.value;
  set isFilterAndClearValid(value) => this._isFilterAndClearValid.value = value;
  //error
  RxBool _hasError = false.obs;
  get hasError => this._hasError.value;
  set hasError(value) => this._hasError.value = value;
  bool checkIfFilterAndClearValid(){
    isFilterAndClearValid = false;
    if(
        noteController.text.isNotEmpty){
      isFilterAndClearValid = true;
      return true;
    }
    return false;
  }
  List<PurchaseItemModel> items = [];
  RxBool _itemsLoading = false.obs;
  get itemsLoading => this._itemsLoading.value;




  set itemsLoading(value) => this._itemsLoading.value = value;

  RxList<int> _ids = RxList([]);
  List<int> get ids => this._ids;
  set ids(List<int> value) => this._ids.value = value;


  void loadPurchaseItemsData() async {
    ids = [];
    items =[];
    itemsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.getOrderItems+id,
    );
    if(response.success){
      response.data.forEach((element){
        ids.add(0);
        items.add(PurchaseItemModel.fromJson(element));
      });
      itemsLoading =false;
    }else{
      hasError = true;
    }
  }

  late PurchaseDetailModel purchaseDetail;
  RxBool _detailLoading = false.obs;
  get detailLoading => this._detailLoading.value;
  set detailLoading(value) => this._detailLoading.value = value;

  void loadPurchaseDetailData() async {
    items =[];
    detailLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.getOrderDetails+id,
    );
    if(response.success){
      purchaseDetail = PurchaseDetailModel.fromJson(response.data[0]);
      detailLoading =false;
    }else{
      hasError = true;
      appController.showToast(Get.context!, message: response.message);
    }
  }

  rePayOrder(BuildContext context)async{
    ResponseModel response;
    response = await dataController.postData(
        url: API.rePayApi,
        body: {
          "order_id": id,
        }
    );
    if(response.result??false){
      Get.back();
      Get.to(StripePayment(isFromCart: false),arguments: {'url': response.data['payment_url']});
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  reOrder(BuildContext context)async{
    ResponseModel response;
    response = await dataController.postData(
        url: API.reOrderApi,
        body: {
          "order_id": id,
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

  addProductToIds(int index,int id){
    ids[index] = id;
    print(ids);
  }

  removeProductFromIds(int index){
    ids[index] = 0;
    print(ids);
  }

  returnOrder(BuildContext context)async{

    List<int> idsStep = [];
    for(int i=0;i< ids.length;i++){
      if(ids[i]!=0) {
        idsStep.add(ids[i]);
      }
    }
    print(idsStep);
    ResponseModel response;
    response = await dataController.postData(
        url: API.returnOrderApi,
        body: {
          "order_id": id,
          'products': idsStep,
          "reason":noteController.text
        }
    );
    if(response.result??false){

      Get.back();
      noteController.text='';
      ids.forEach((element) {element=0;});
      appController.showToast(context, message: response.message,status: ToastStatus.success);
      Nav.to(Pages.cart,preventDuplicates: false);
    }else{

      noteController.text='';

      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  loadPage(){
    loadPurchaseItemsData();
    loadPurchaseDetailData();
  }

  @override
  void onInit() async {
    super.onInit();
     id = Get.arguments['id'].toString();
    loadPage();
  }
}