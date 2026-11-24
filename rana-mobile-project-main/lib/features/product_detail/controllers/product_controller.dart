
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/constants/role.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/controllers/global_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/pagination/controller.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/cart/cart/cart_controller.dart';
import 'package:rana/features/nav_bar_pages/home/models/product_model.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:rana/features/product_detail/models/product_detail_model.dart';
import 'package:rana/features/product_detail/models/wishlist_product_data_model.dart';
import 'package:rana/features/profile/wishlist/models/wish_product_model.dart';
import 'package:rana/features/profile/wishlist/wishlist_controller.dart';

class ProductController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();
  GlobalController globalController = Get.find();
  NavBarController navBarController = Get.find();

  RxInt selectedImage = 0.obs;
  RxInt counter = 1.obs;
  late int totalProductQty;

  String variant= '';
  late String endPoint;

  RxDouble _totalPrice = 0.0.obs;
  get totalPrice => this._totalPrice.value;
  set totalPrice(value) => this._totalPrice.value = value;

  RxBool _downloadFavData = false.obs;
  get downloadFavData => this._downloadFavData.value;
  set downloadFavData(value) => this._downloadFavData.value = value;

  RxBool _favProduct = false.obs;
  get favProduct => this._favProduct.value;
  set favProduct(value) => this._favProduct.value = value;

  RxList<PhotoModel> _productPhotos = RxList<PhotoModel>([]);
  List<PhotoModel> get productPhotos => this._productPhotos;
  set productPhotos(List<PhotoModel> value) => this._productPhotos.value = value;



  increment(num price,context){
    if(counter.value<=totalProductQty){
      counter.value++;
      totalPrice = totalPrice + price;
    }else{
      appController.showToast(context, message: "you can't add more than this limit".tr);
    }
  }

  decrement(num price){
    if(counter.value>1) {
      counter.value--;
      totalPrice = totalPrice - price;
    }
  }

  late ProductDetailModel detail;
  late WishListProductDataModel wishListData;
  RxBool _detailsLoading = false.obs;
  get detailsLoading => this._detailsLoading.value;
  set detailsLoading(value) => this._detailsLoading.value = value;

  void loadProductDetailData() async {
    detailsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.productDetail+endPoint,
    );
    if(response.success){
      detail = ProductDetailModel.fromJson(response.data[0]);
      if(detail.variants.isNotEmpty){
        optionPrice = detail.variants[0].price;
        totalProductQty = detail.variants[0].qty;
        if(detail.colors.isNotEmpty){
          selectedColor = detail.colors[0].name;
          variant = selectedColor;
        }
        if(detail.options.isNotEmpty){
          for(int i=0;i<detail.options.length;i++){
            selectedOptions.add(detail.options[i].options[0]);
            variant = variant+'-${selectedOptions[i]}';
          }
        }
        changeVariantImages();
      }else{
        optionPrice = detail.calculablePrice;
      }
      totalPrice = optionPrice;
      detailsLoading =false;
    }else{
      appController.showToast(Get.context!, message: response.message);
    }
  }

  wishListCheckProduct() async {
    downloadFavData =true;
    ResponseModel response;
    response = await dataController.getData(
        url: API.wishListCheckProduct,
        param: {
          "product_id": endPoint
        }
    );
    if(response.result??false){
      wishListData = WishListProductDataModel.fromJson(response.data);
      favProduct = wishListData.isInWishlist;
      print('wishListData ${wishListData.isInWishlist}');
      print('favProduct ${favProduct}');
      downloadFavData =false;
    }
  }

  List<ProductModel> products = [];
  RxBool _relatedProductLoading = false.obs;
  get relatedProductLoading => this._relatedProductLoading.value;
  set relatedProductLoading(value) => this._relatedProductLoading.value = value;

  void loadRelatedProductData() async {
    relatedProductLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.relatedProduct+endPoint,
    );
    if(response.success){
      response.data.forEach((element) => products.add(ProductModel.fromJson(element)));
      relatedProductLoading =false;
    }
  }

  favOnTap(context){
    if(appController.role == Role.guest){
      appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
      return;
    }else{
      favProduct = !favProduct;
    }
  }


  addProductToWishList()async{
    ResponseModel response;
    response = await dataController.getData(
        url: API.addProductToWishList,
        param: {
          "product_id": detail.id
        }
    );
    if(response.result??false){
      globalController.counters.wishListItemCount++;
      try{
        Get.find<PaginationController<WishProductModel>>(tag: ControllersTags.wishListTag).refreshData();
        // WishListController controller = Get.find();
        // controller.loadWishListData();
      }catch(e){

      }
    }
  }


  buyProductNow(BuildContext context)async{
    if(appController.role == Role.guest){
      Get.back();
      appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
      return;
    }
    if(detailsLoading){
      print('in loading');
      Get.back();
      appController.showToast(context, message: 'Please wait until the download finished'.tr,status: ToastStatus.warning);
      return;
    }
    ResponseModel response;
    response = await dataController.postData(
        url: API.addToCartApi,
        body: {
          "user_id": appController.user.id,
          "id": detail.id,
          "quantity": counter.value,
          "variant" : variant,
        }
    );
    if(response.result??false){
      try{
        globalController.counters.cartItemCount++;
        appController.showToast(context, message: response.message,status: ToastStatus.success);
        CartController controller = Get.find();
        controller.loadCartData(context);
      }catch(e){
        globalController.loadCountersData();
      }
      Navigator.of(context).popUntil((route) => route.isFirst);
      navBarController.selectedIndex=2;
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  addProductToCart(BuildContext context)async{
    if(appController.role == Role.guest){
      Get.back();
      appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
      return;
    }
    if(detailsLoading){
      print('in loading');
      appController.showToast(context, message: 'Please wait until the download finished'.tr,status: ToastStatus.warning);
      Get.back();
      return;
    }
    ResponseModel response;
    response = await dataController.postData(
        url: API.addToCartApi,
        body: {
          "user_id": appController.user.id,
          "id": detail.id,
          "quantity": counter.value,
          "variant" : variant,
        }
    );
    if(response.result??false){
      Get.back();
      try{
        globalController.counters.cartItemCount++;
        appController.showToast(context, message: response.message,status: ToastStatus.success);
        CartController controller = Get.find();
        controller.loadCartData(context);
      }catch(e){
        globalController.loadCountersData();
      }
    }else{
      Get.back();
      appController.showToast(context, message: response.message);
    }
  }

  removeProductFromWishList()async{
    ResponseModel response;
    response = await dataController.postData(
        url: API.removeProductToWishList,
        body: {
          "user_id": appController.user.id,
          "product_id": detail.id
        }
    );
    if(response.result??false){
      globalController.counters.wishListItemCount--;
    }
  }

  addRemoveProductFromWishList(){
    if(wishListData.isInWishlist==favProduct) return;
    if(wishListData.isInWishlist==false&&favProduct==true){
      addProductToWishList();
    }
    if(wishListData.isInWishlist==true&&favProduct==false){
      removeProductFromWishList();
    }
  }


  //////options and colors section
  RxString _selectedColor = ''.obs;
  get selectedColor => this._selectedColor.value;
  set selectedColor(value) => this._selectedColor.value = value;



  RxList<String> _selectedOptions = RxList<String>([]);
  List<String> get selectedOptions => this._selectedOptions;
  set selectedOptions(List<String> value) => this._selectedOptions.value = value;


  RxDouble _optionPrice = 0.0.obs;
  get optionPrice => this._optionPrice.value;
  set optionPrice(value) => this._optionPrice.value = value;


  RxString _optionSku = ''.obs;
  get optionSku => this._optionSku.value;
  set optionSku(value) => this._optionSku.value = value;




  changeSelectedColor(String color){
    selectedColor = color;
    changeVariantImages();
  }

  changeSelectedOption(int index,String option){
    selectedOptions[index]=option;
    changeVariantImages();
  }

  changeVariantImages(){
    variant = selectedColor;
    if(selectedOptions.isNotEmpty){
      for(int i=0;i< selectedOptions.length;i++)
        variant = variant+'-${selectedOptions[i]}';
    }
    productPhotos=[];
    for(int index=0;index<detail.photos.length;index++){
      if(detail.photos[index].variant==variant){
        productPhotos.add(detail.photos[index]);
      }
    }
    if(productPhotos.isEmpty){
      for(int index=0;index<detail.photos.length;index++){
        if(detail.photos[index].variant==''){
          productPhotos.add(detail.photos[index]);
        }
      }
    }
    if(productPhotos.isNotEmpty){
      selectedImage.value = 0;
    }
  }

  @override
  void onInit() async {
    super.onInit();
    endPoint = Get.arguments['endPoint'];
    loadProductDetailData();
    loadRelatedProductData();
    wishListCheckProduct();
  }

  @override
  void onClose() async {
    addRemoveProductFromWishList();
    super.onClose();
  }

}