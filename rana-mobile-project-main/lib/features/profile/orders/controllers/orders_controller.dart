import 'package:dio/dio.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:get/get.dart';

class OrdersController extends GetxController{

 DataController dataController = Get.find();
 AppController appController = Get.find();

 Future<ResponseModel> loadPurchasesData(int page, CancelToken cancel) async =>
     await dataController.getData(
      url: API.getOrdersList,
      param: {
       'page': page,
       'per_page': 12
      },
      cancel: cancel,
     );


 @override
 void onInit() async {
  super.onInit();
 }

}