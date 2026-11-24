
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/features/profile/returned_order/models/returned_order_detail_model.dart';

import '../../../../core/controllers/app_controller.dart';


class ReturnedOrderDetailController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();

  late String id;
  late ReturnedOrderDetailModel orderDetail;
  RxBool _detailLoading = false.obs;
  get detailLoading => this._detailLoading.value;
  set detailLoading(value) => this._detailLoading.value = value;


  void loadPurchaseDetailData() async {
    detailLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.returnOrderDetailApi(id),
    );
    if(response.success){
      orderDetail = ReturnedOrderDetailModel.fromJson(response.data);
      detailLoading =false;
    }else{
      detailLoading =true;
      appController.showToast(Get.context!, message: response.message);
    }
  }

  @override
  void onInit() async {
    super.onInit();
    id = Get.arguments['id'].toString();
    loadPurchaseDetailData();
  }
}