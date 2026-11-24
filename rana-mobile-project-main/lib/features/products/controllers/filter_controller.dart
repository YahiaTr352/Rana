
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class FilterController extends GetxController{
  RxString selectedCategory = ''.obs;
  RxInt selectedBrandIndex = 10.obs;
  RxInt selectedReviewIndex = 10.obs;
  TextEditingController fromPriceController = TextEditingController();
  TextEditingController toPriceController = TextEditingController();

  bool isCategorySelected(String type){
    return selectedCategory.value == type;
  }

  void onCategorySelected(String type){
    selectedCategory.value = type;
  }

  bool isReviewSelected(int index){
    return selectedReviewIndex.value == index;
  }

  void onReviewSelected(int index){
    selectedReviewIndex.value = index;
  }

  bool isBrandSelected(int index){
    return selectedBrandIndex.value == index;
  }

  void onBrandSelected(int index){
    selectedBrandIndex.value = index;
  }

  void clearFilter(){
    selectedReviewIndex.value =10;
    selectedBrandIndex.value =10;
    selectedCategory.value ='';
    fromPriceController.text='';
    toPriceController.text='';
  }

}