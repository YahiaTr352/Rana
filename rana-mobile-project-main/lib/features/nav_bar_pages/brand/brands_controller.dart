import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:get/get.dart';

import 'models/brand_model.dart';

class BrandsController extends GetxController{

  DataController dataController = Get.find();
  AppController appController = Get.find();

  List<BrandModel> brands = [];
  RxBool _brandsLoading = false.obs;
  get brandsLoading => this._brandsLoading.value;
  set brandsLoading(value) => this._brandsLoading.value = value;

  RxBool _hasBrandsError = false.obs;
  get hasBrandsError => this._hasBrandsError.value;
  set hasBrandsError(value) => this._hasBrandsError.value = value;

  String brandsError = '';

  void loadBrandsData() async {
    brands = [];
    brandsLoading =true;
    hasBrandsError =false;
    await appController.internetChecker();
    ResponseModel response;
    response = await dataController.getData(
      url: API.brands,
    );
    if(response.success){
      response.data.forEach((element) => brands.add(BrandModel.fromJson(element)));
      brandsLoading =false;
    }else{
      brandsLoading =false;
      hasBrandsError = true;
      brandsError = response.message;
    }
  }

  @override
  void onInit() async {
    super.onInit();
    loadBrandsData();
  }
}