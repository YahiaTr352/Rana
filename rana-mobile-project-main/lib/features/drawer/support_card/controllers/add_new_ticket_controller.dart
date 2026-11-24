
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData,MultipartFile;
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/toast.dart';

class AddNewTicketController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();

  TextEditingController subject = TextEditingController();
  TextEditingController detail = TextEditingController();

  final ImagePicker picker = ImagePicker();
  File? imageFile;
  RxString filename = RxString('');

  imgFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if(pickedFile!=null){
      imageFile = File(pickedFile.path);
      filename.value = imageFile!.path.split("/").last;
    }
  }

  //========= Validator Variable =============
  Rx<String> _subjectError = ''.obs;
  String get subjectError => this._subjectError.value;
  set subjectError(String value) => this._subjectError.value = value;

  Rx<String> _detailError = ''.obs;
  String get detailError => this._detailError.value;
  set detailError(String value) => this._detailError.value = value;

  addNewTicket() async {
    if(!validateForm()) return;
    var formData = FormData.fromMap({
      'subject': subject.text,
      'details': detail.text,
    });
    if (imageFile != null) {
      formData.files.add(MapEntry('image', await MultipartFile.fromFile(imageFile!.path)));
      formData.fields.add(MapEntry('filename', filename.value));
    }
    // Get.back();
    // print(formData.files);
    // print(formData.fields);
    ResponseModel response;
    response = await dataController.postData(
        url: API.addNewTicket,
        body: formData
    );
    if(response.result??false){
      Get.back();
      Get.back(result: true);
      appController.showToast(Get.context!, message: response.message!,status: ToastStatus.success);
    }else{
      Get.back();
      appController.showToast(Get.context!, message: response.message!);
    }
  }


  bool validateForm(){
    if(subject.text.isEmpty){
      Get.back();
      subjectError = Validator.notNullValidation(subject.text)??'';
      return false;
    }else{
      subjectError = '';
    }

    if(detail.text.isEmpty){
      Get.back();
      detailError = Validator.notNullValidation(detail.text)??'';
      return false;
    }else{
      detailError = '';
    }
    return true;
  }

}
