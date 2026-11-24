

import 'package:dio/dio.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/param_names.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/features/profile/notifications/models/notification_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/controllers/app_controller.dart';

class NotificationsController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();

  // ScrollController scrollController = ScrollController();

  Future<ResponseModel> loadNotificationsData(int page, CancelToken cancel) async =>
      await dataController.getData(
        url: API.getNotifications,
        param: {
          'page': page
        },
        cancel: cancel,
      );
  // int page =1;
  // late Map<String,dynamic> param ={
  //   ParamNames.pageLabel : page
  // };

  // RxList<NotificationModel> _notifications = RxList<NotificationModel>([]);
  // List<NotificationModel> get notifications => this._notifications;
  // set notifications(List<NotificationModel> value) => this._notifications.value = value;
  //
  // RxBool _notificationsLoading = false.obs;
  // get notificationsLoading => this._notificationsLoading.value;
  // set notificationsLoading(value) => this._notificationsLoading.value = value;


  // void loadNotificationsData(BuildContext context) async {
  //   page =1;
  //   param[ParamNames.pageLabel] =page;
  //   notifications = [];
  //   notificationsLoading =true;
  //   ResponseModel response;
  //   response = await dataController.getData(
  //     url: API.getNotifications,
  //     param: param
  //   );
  //   if(response.result??false){
  //     response.data.forEach((element) => notifications.add(NotificationModel.fromJson(element)));
  //     notificationsLoading =false;
  //   }else{
  //     appController.showToast(context, message: response.message);
  //   }
  // }
  //
  // Future<void> loadNotificationsDataAgain(BuildContext context) async {
  //   page++;
  //   param[ParamNames.pageLabel]=page;
  //   ResponseModel response;
  //   response = await dataController.getData(
  //       url: API.getNotifications,
  //       param: param
  //   );
  //   if(response.result??false){
  //     print('notifications length ${notifications.length}');
  //     response.data['data'].forEach((element) => notifications.add(NotificationModel.fromJson(element)));
  //     print('notifications length ${notifications.length}');
  //   }else{
  //     page--;
  //   }
  // }

  @override
  void onInit() async {
    super.onInit();
    // loadNotificationsData(Get.context!);
  }
}