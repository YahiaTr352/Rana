import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:get/get.dart';
import 'models/flash_deal_model.dart';


class FlashController extends GetxController{

  DataController dataController = Get.find();


  List<FlashDealModel> deals = [];
  RxBool _dealsLoading = false.obs;
  get dealsLoading => this._dealsLoading.value;
  set dealsLoading(value) => this._dealsLoading.value = value;

  void loadFlashDeals() async {
    deals.clear();
    dealsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.flashDeals,
    );
    if(response.success){
      response.data.forEach((element){
        FlashDealModel flash = FlashDealModel.fromJson(element);
        flash.hours = flash.date.hour;
        flash.minutes = flash.date.minute;
        flash.seconds = flash.date.second;
        flash.days = flash.date.day;
        deals.add(flash);
      });
      dealsLoading =false;
    }
  }

  @override
  void onInit() async {
    super.onInit();
    loadFlashDeals();
  }

}