
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/features/nav_bar_pages/home/models/category_model.dart';
import 'package:get/get.dart';

class CategoryController extends GetxController{
  DataController dataController = Get.find();

  RxBool _categoryLoading = false.obs;
  List<CategoryModel> categories = [];
  get categoryLoading => this._categoryLoading.value;
  set categoryLoading(value) => this._categoryLoading.value = value;

  void loadCategoryData() async {
    categoryLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.categoryApi,
    );
    if(response.success){
      response.data.forEach((element) => categories.add(CategoryModel.fromJson(element)));
      categoryLoading =false;
    }
  }

  @override
  void onInit() async {
    super.onInit();
    loadCategoryData();
  }

}