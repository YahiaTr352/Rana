

import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/features/drawer/coupons/models/coupon_model.dart';

class CouponsController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();

  List<CouponModel> couponList = [];

  RxBool _couponLoading = false.obs;
  get couponLoading => this._couponLoading.value;
  set couponLoading(value) => this._couponLoading.value = value;

  void loadCouponsData() async {
    couponList = [];
    couponLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.getCoupons,
    );
    if(response.result!){
      response.data.forEach((element) => couponList.add(CouponModel.fromJson(element)));
      couponLoading =false;
    }
  }

  @override
  void onInit() async {
    super.onInit();
    loadCouponsData();
  }
}