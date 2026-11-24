

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/param_names.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/features/nav_bar_pages/brand/models/brand_model.dart';
import 'package:rana/features/nav_bar_pages/home/models/category_model.dart';
import 'package:rana/features/nav_bar_pages/home/models/product_model.dart';
import 'package:rana/features/products/products_list_page.dart';

class productsController extends GetxController{

  DataController dataController = Get.find();
  AppController appController = Get.find();

  final formKey = GlobalKey<FormState>();
  String tag='';
  String type='';
  String? categoryId;
  String? brandId;
  String? flashId;
  String? relatedProductId;
  int? rate;
  String? search;
  String sort='DESC';
  int? priceFrom;
  int? priceTo;

  int page =1;
  TextEditingController searchController = TextEditingController();

  late Map<String,dynamic> param ={
    ParamNames.sortLabel :sort,
    ParamNames.pageLabel: page
  };

  RxList<ProductModel> _products = RxList<ProductModel>([]);
  List<ProductModel> get products => this._products;
  set products(List<ProductModel> value) => this._products.value = value;

  final ScrollController scrollController = ScrollController();

  RxBool _productsLoading = false.obs;
  get productsLoading => this._productsLoading.value;
  set productsLoading(value) => this._productsLoading.value = value;

  RxBool _hasProductsError = false.obs;
  get hasProductsError => this._hasProductsError.value;
  set hasProductsError(value) => this._hasProductsError.value = value;

  String productsError = '';

  Future<void> loadProductsData() async {
    page=1;
    param[ParamNames.pageLabel]=page;
    products =[];
    productsLoading =true;
    hasProductsError =false;
    ResponseModel response;
    response = await dataController.getData(
        url: API.filterProductList,
        param: param
    );
    if(response.success){
      response.data.forEach((element) => products.add(ProductModel.fromJson(element)));
      productsLoading =false;
    }else{
      productsLoading =false;
      hasProductsError = true;
      productsError = response.message;
      appController.showToast(Get.context!, message: response.message);
    }
  }

  Future<void> loadProductsDataAgain() async {
    page++;
    param[ParamNames.pageLabel]=page;
    ResponseModel response;
    response = await dataController.getData(
        url: API.filterProductList,
        param: param
    );
    if(response.success){
      response.data.forEach((element) => products.add(ProductModel.fromJson(element)));
    }else{
      page--;
    }
  }

  initParam(){
    if(type=='category'){
      categoryId = Get.arguments[0]['id'];
      param[ParamNames.categoryLabel]= categoryId;
      loadSubCategoryData();
      tag = categoryId!;
    }else if(type=='brand'){
      brandId = Get.arguments[0]['id'];
      param[ParamNames.brandLabel]= brandId;
    }else if(type=='flash'){
      flashId = Get.arguments[0]['id'];
      param[ParamNames.flashLabel]= flashId;
    }else if(type=='related_product'){
      relatedProductId = Get.arguments[0]['id'];
      param[ParamNames.relatedProductLabel]= relatedProductId;
    }else if(type=='search'){
      search = Get.arguments[0]['search'];
      searchController.text = search!;
      param[ParamNames.searchLabel]= search;
    }

    if(type!='category'){
      loadCategoryData();
    }
    if(type!='brand'){
      loadBrandsData();
    }
  }

  changeProductSorting(){
    page=1;
    param[ParamNames.pageLabel]= page;
    sort= sort=='DESC'?'ASC':'DESC';
    param[ParamNames.sortLabel]= sort;
    loadProductsData();
  }


  ////////////filter section
  RxInt filterSelectedCategoryId = 0.obs;
  RxInt filterSelectedBrandId = 0.obs;
  RxInt filterSelectedReviewIndex = 10.obs;
  TextEditingController fromPriceController = TextEditingController();
  TextEditingController toPriceController = TextEditingController();

  List<BrandModel> brands = [];
  RxBool _brandsLoading = false.obs;
  get brandsLoading => this._brandsLoading.value;
  set brandsLoading(value) => this._brandsLoading.value = value;

  List<CategoryModel> categories = [];
  RxBool _categoryLoading = false.obs;
  get categoryLoading => this._categoryLoading.value;
  set categoryLoading(value) => this._categoryLoading.value = value;

  RxList<CategoryModel> subCategory = RxList([]);
  RxBool _subCategoryLoading = false.obs;
  get subCategoryLoading => this._subCategoryLoading.value;
  set subCategoryLoading(value) => this._subCategoryLoading.value = value;

  Rx<String> _priceError = ''.obs;
  String get priceError => this._priceError.value;
  set priceError(String value) => this._priceError.value = value;

  bool isCategorySelected(int id){
    return filterSelectedCategoryId.value == id;
  }

  void onCategorySelected(int id){
    filterSelectedCategoryId.value = id;
    checkIfFilterAndClearValid();
  }

  bool isBrandSelected(int id){
    return filterSelectedBrandId.value == id;
  }

  void onBrandSelected(int id){
    filterSelectedBrandId.value = id;
    checkIfFilterAndClearValid();
  }

  bool isReviewSelected(int index){
    return filterSelectedReviewIndex.value == index;
  }

  void onReviewSelected(int index){
    filterSelectedReviewIndex.value = index;
    checkIfFilterAndClearValid();
  }

  clearSearchField(){
    searchController.clear();
    param.remove(ParamNames.searchLabel);
  }

  void searchProduct(){
    if(searchController.text.isNotEmpty){
      param[ParamNames.searchLabel] = searchController.text;
    }else{
      param.remove(ParamNames.searchLabel);
    }
    loadProductsData();
  }
  RxInt selectedSubCategory = 0.obs;
  void onSubCategorySelected(CategoryModel category){
    if(category.numberOfChildren!=0){
      categoryId = category.id.toString();
      selectedSubCategory.value = category.id;
      Get.to(ProductsListPage(
        id: category.id.toString(),
        type: 'category',
      ),arguments: [{'type':'category','id':category.id.toString()}],preventDuplicates: false);
      // loadSubCategoryData();
    }
    selectedSubCategory.value = category.id;
    filterSelectedCategoryId.value = category.id;
    param[ParamNames.categoryLabel] = category.id;
    loadProductsData();
  }

  RxBool _isFilterAndClearValid = false.obs;
  get isFilterAndClearValid => this._isFilterAndClearValid.value;
  set isFilterAndClearValid(value) => this._isFilterAndClearValid.value = value;

  bool checkIfFilterAndClearValid(){
    isFilterAndClearValid = false;
    if((type != 'brand'&&filterSelectedBrandId.value !=0)||
        (type != 'category'&&filterSelectedCategoryId.value !=0)||
        filterSelectedReviewIndex.value !=10 ||
        fromPriceController.text.isNotEmpty ||
        toPriceController.text.isNotEmpty){
      isFilterAndClearValid = true;
      return true;
    }
    return false;
  }

  void clearFilter(){
    if(isFilterAndClearValid){
      if(filterSelectedCategoryId.value !=0&&type != 'category'){
        param.remove(ParamNames.categoryLabel);
      }
      if(filterSelectedBrandId.value !=0&&type != 'brand'){
        param.remove(ParamNames.brandLabel);
      }
      if(filterSelectedReviewIndex.value !=10){
        param.remove(ParamNames.rateLabel);
      }
      if(fromPriceController.text!=''){
        param.remove(ParamNames.priceFromLabel);
      }
      if(toPriceController.text!=''){
        param.remove(ParamNames.priceToLabel);
      }
      type != 'category'? filterSelectedCategoryId.value =0:null;
      type != 'brand'? filterSelectedBrandId.value =0:null;
      filterSelectedReviewIndex.value =10;
      fromPriceController.text='';
      toPriceController.text='';
      loadProductsData();
      checkIfFilterAndClearValid();
    }
  }

  void applyFilter(){
    if(isFilterAndClearValid){
      if(fromPriceController.text!=''&&toPriceController.text!=''){
        if(double.tryParse(fromPriceController.text)!>double.tryParse(toPriceController.text)!){
          priceError = 'From price must be lower than to price'.tr;
          return;
        }else if(double.tryParse(fromPriceController.text)==double.tryParse(toPriceController.text)){
          priceError = 'From price and to price must not be equal'.tr;
          return;
        }else{
          priceError = '';
        }
      }
      if(fromPriceController.text==''&&toPriceController.text!=''){
        priceError = 'You must enter From price'.tr;
        return;
      }else{
        priceError = '';
      }
      if(fromPriceController.text!=''){
        param[ParamNames.priceFromLabel]=fromPriceController.text;
      }
      if(toPriceController.text!=''){
        param[ParamNames.priceToLabel]=toPriceController.text;
      }
      if(filterSelectedCategoryId.value!=0){
        param[ParamNames.categoryLabel]=filterSelectedCategoryId.value;
      }
      if(filterSelectedBrandId.value!=0){
        param[ParamNames.brandLabel]=filterSelectedBrandId.value;
      }
      if(filterSelectedReviewIndex.value!=10){
        param[ParamNames.rateLabel]=filterSelectedReviewIndex.value;
      }
      Get.back();
      loadProductsData();
    }
  }

  void loadBrandsData() async {
    brands = [];
    brandsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.brands,
    );
    if(response.success){
      response.data.forEach((element) => brands.add(BrandModel.fromJson(element)));
      brandsLoading =false;
    }
  }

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

  void loadSubCategoryData() async {
    subCategory.value = [];
    subCategoryLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.subCategoryApi+categoryId!,
    );
    if(response.success){
      response.data.forEach((element) => subCategory.add(CategoryModel.fromJson(element)));
      subCategoryLoading =false;
    }
  }

  initialPage(){
    initParam();
    loadProductsData();
  }

  @override
  void onInit() async {
    super.onInit();
    type = Get.arguments[0]['type'];
    initialPage();
  }

  @override
  void onClose() {
    super.onClose();
    searchController.dispose();
    toPriceController.dispose();
    fromPriceController.dispose();
  }


}