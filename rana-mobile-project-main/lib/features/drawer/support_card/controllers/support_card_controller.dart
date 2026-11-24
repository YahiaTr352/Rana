
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/param_names.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/features/drawer/support_card/models/support_card_model.dart';

class SupportCardController extends GetxController{

  DataController dataController = Get.find();
  AppController appController = Get.find();

  int page =1;
  ScrollController scrollController = ScrollController();
  late Map<String,dynamic> param ={
    ParamNames.pageLabel : page
  };

  RxList<SupportCardModel> _cards = RxList([]);
  List<SupportCardModel> get cards => this._cards;
  set cards(List<SupportCardModel> value) => this._cards.value = value;

  RxBool _cardsLoading = false.obs;
  get cardsLoading => this._cardsLoading.value;
  set cardsLoading(value) => this._cardsLoading.value = value;

  void loadSupportCardData() async {
    page =1;
    param[ParamNames.pageLabel] =page;
    cards = [];
    cardsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
        url: API.getSupportCardTickets,
        param: param
    );
    if(response.success){
      response.data["tickets"].forEach((element) => cards.add(SupportCardModel.fromJson(element)));
      cardsLoading =false;
    }
  }

  void loadSupportCardDataAgain() async {
    page++;
    param[ParamNames.pageLabel]=page;
    ResponseModel response;
    response = await dataController.getData(
        url: API.getWishList,
        param: param
    );
    if(response.success){
      response.data is List? ((response.data as List)==[]) ? null : null: response.data["tickets"].forEach((element) => cards.add(SupportCardModel.fromJson(element)));
    }else{
      page--;
    }
  }

  navigateToAddAddress()async{
    await Nav.to(Pages.supportCardTicket)?.then((value) => value?loadSupportCardData():null);
  }

  @override
  void onInit() async {
    super.onInit();
    loadSupportCardData();
  }
}