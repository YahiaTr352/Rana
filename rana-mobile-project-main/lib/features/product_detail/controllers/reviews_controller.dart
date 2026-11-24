
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/param_names.dart';
import 'package:rana/core/constants/role.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/product_detail/models/rate_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReviewsController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();
  final formKey = GlobalKey<FormState>();

  int page =1;
  final ScrollController scrollController = ScrollController();
  late Map<String,dynamic> param ={
    ParamNames.pageLabel: page,
    'perPage': 5,
  };

  TextEditingController comment = TextEditingController();
  RxDouble rate = 0.0.obs;

  late String id;
  RxInt totalReviews =0.obs;
  RxDouble average= 0.0.obs;

  late ReviewModel newReview;

  RxList<ReviewModel> _reviews = RxList<ReviewModel>([]);
  List<ReviewModel> get reviews => this._reviews;
  set reviews(List<ReviewModel> value) => this._reviews.value = value;

  RxBool _reviewsListLoading = false.obs;
  get reviewsListLoading => this._reviewsListLoading.value;
  set reviewsListLoading(value) => this._reviewsListLoading.value = value;


  //========= Validator Variable =============
  Rx<String> _errorLabel = ''.obs;
  String get errorLabel => this._errorLabel.value;
  set errorLabel(String value) => this._errorLabel.value = value;

  Rx<String> _commentError = ''.obs;
  String get commentError => this._commentError.value;
  set commentError(String value) => this._commentError.value = value;


  bool visibleReviewSection(){
    return appController.role!=Role.guest;
  }

  void loadReviewsListData() async {
    page=1;
    param[ParamNames.pageLabel]=page;
    reviews =[];
    reviewsListLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.productListReviews+ id,
      param: param
    );
    if(response.success){
      response.data.forEach((element) => reviews.add(ReviewModel.fromJson(element)));
      reviewsListLoading =false;
    }else{
      appController.showToast(Get.context!, message: response.message);
      // reviewsListLoading =false;
    }
  }

  Future<void> loadReviewsDataAgain() async {
    page++;
    param[ParamNames.pageLabel]=page;
    ResponseModel response;
    response = await dataController.getData(
        url: API.productListReviews+ id,
        param: param
    );
    if(response.success){
      response.data.forEach((element) => reviews.add(ReviewModel.fromJson(element)));
    }else{
      page--;
    }
  }

  void loadReviewsData() async {
    reviews =[];
    ResponseModel response;
    response = await dataController.getData(
      url: 'product/rate/'+ id,
    );
    if(response.result??false){
      print('response.data ${response.data['total']}');
      totalReviews.value= response.data['total'];
      average.value= double.tryParse(response.data['average'].toString())??0;
    }else{
      appController.showToast(Get.context!, message: response.message,status: ToastStatus.fail);
    }
  }

  void addReview() async {
    if(!validateForm()) return;
    newReview = ReviewModel(
        userId: appController.user.id,
        userName: appController.user.name.value,
        avatar: appController.user.avatarOriginal.value,
        rating: rate.value,
        comment: comment.text,
        time: 'Just Now'.tr
    );
    ResponseModel response;
    response = await dataController.postData(
      url: API.addReview,
      body: newReview.toJson(id)
    );
    if(response.success){
      reviews.add(newReview);
      // response.data.forEach((element) => reviews.add(ReviewModel.fromJson(element)));
      Get.back();
      appController.showToast(Get.context!, message: response.message);
      loadReviewsData();
    }else{
      Get.back();
      appController.showToast(Get.context!, message: response.message,status: ToastStatus.fail);
    }
  }

  bool validateForm(){
    if(comment.text.isEmpty){
      Get.back();
      commentError = Validator.notNullValidation(comment.text)??'';
      return false;
    }else{
      commentError = '';
    }
    if(comment.text.isNotEmpty&&rate.value==0){
      Get.back();
      errorLabel = Validator.ratingValidation(rate.value);
      return false;
    }else{
      errorLabel = '';
    }

    return true;
  }


  @override
  void onInit() async {
    super.onInit();
    id = Get.arguments['id'].toString();
    loadReviewsData();
    loadReviewsListData();
  }

}