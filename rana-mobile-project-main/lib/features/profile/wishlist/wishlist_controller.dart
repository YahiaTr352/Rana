
import 'package:dio/dio.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/constants/param_names.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/controllers/global_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/widgets/pagination/controller.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/wishlist/models/wish_product_model.dart';

class WishListController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();
  GlobalController globalController = Get.find();


  Future<ResponseModel> loadWishListData(int page, CancelToken cancel) async =>
      await dataController.getData(
        url: API.getWishList,
        param: {
          'page': page
        },
        cancel: cancel,
      );


  removeProductFromWishList({required int index,required int id})async{
    ResponseModel response;
    response = await dataController.getData(
      url: API.removeProductToWishList,
      param: {
        "product_id": id
      }
    );
    if(response.result??false){
      globalController.counters.wishListItemCount--;
      Get.find<PaginationController<WishProductModel>>(tag: ControllersTags.wishListTag).data.removeAt(index);
      appController.showToast(Get.context!, message: response.message,status: ToastStatus.success);
    }else{
      appController.showToast(Get.context!, message: response.message);
    }
  }

  @override
  void onInit() async {
    super.onInit();
  }

}