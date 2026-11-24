import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/role.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/nav_bar_pages/home/models/category_model.dart';
import 'package:rana/features/nav_bar_pages/home/models/product_model.dart';

class HomePageController extends GetxController {
  DataController dataController = Get.find();
  AppController appController = Get.find();

  List<String> sliderImages = [];
  RxBool _slidersLoading = false.obs;
  get slidersLoading => this._slidersLoading.value;
  set slidersLoading(value) => this._slidersLoading.value = value;

  void loadSliderImagesData() async {
    sliderImages =[];
    slidersLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.sliderImages,
    );
    if(response.success){
      response.data.forEach((element) => sliderImages.add(element['photo']));
      slidersLoading =false;
    }
  }

  List<CategoryModel> categories = [];
  RxBool _categoryLoading = false.obs;
  get categoryLoading => this._categoryLoading.value;
  set categoryLoading(value) => this._categoryLoading.value = value;

  void loadCategoryData() async {
    categories = [];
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


  List<ProductModel> products = [];
  RxBool _productsLoading = false.obs;
  get productsLoading => this._productsLoading.value;
  set productsLoading(value) => this._productsLoading.value = value;

  void loadProductsData() async {
    products =[];
    productsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.productNewArriveHome,
    );
    if(response.success){
      response.data.forEach((element) => products.add(ProductModel.fromJson(element)));
      productsLoading =false;
    }
  }


  List<ProductModel> bestSellerProducts = [];
  RxBool _bestSellerProductsLoading = false.obs;
  get bestSellerProductsLoading => this._bestSellerProductsLoading.value;
  set bestSellerProductsLoading(value) => this._bestSellerProductsLoading.value = value;

  void loadBestSellerProductsData() async {
    bestSellerProducts =[];
    bestSellerProductsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.bestSellerProducts,
    );
    if(response.success){
      response.data.forEach((element) => bestSellerProducts.add(ProductModel.fromJson(element)));
      bestSellerProductsLoading =false;
    }
  }


  List<ProductModel> featureProducts = [];
  RxBool _featureProductsLoading = false.obs;
  get featureProductsLoading => this._featureProductsLoading.value;
  set featureProductsLoading(value) => this._featureProductsLoading.value = value;

  void loadFeatureProductsData() async {
    featureProducts =[];
    featureProductsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.featureProducts,
    );
    if(response.success){
      response.data.forEach((element) => featureProducts.add(ProductModel.fromJson(element)));
      featureProductsLoading =false;
    }
  }

  notificationOnTap(context){
    if(appController.role==Role.guest){
      appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
    }else{
      Nav.to(Pages.notifications);
    }
  }

  initialApis()async{
    loadSliderImagesData();
    loadCategoryData();
    loadBestSellerProductsData();
    loadFeatureProductsData();
    loadProductsData();
    !await appController.internetChecker();
  }

  @override
  void onInit() async {
    super.onInit();
    initialApis();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
