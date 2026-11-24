
import 'dart:convert';
import 'dart:io';
import 'dart:io' as Io;
import 'package:country_pickers/country_picker_dialog.dart';
import 'package:country_pickers/country_picker_dropdown.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:country_pickers/country.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileController extends GetxController{
  AppController appController = Get.find();
  DataController dataController = Get.find();
  final formKey = GlobalKey<FormState>();


  Rxn<Country> country = Rxn<Country>();
  onCountryOnChange(Country selectedCountry){
    country.value = selectedCountry;
  }

  final ImagePicker picker = ImagePicker();
  late String img64;
  RxString _imagePath = ''.obs;
  String get imagePath => this._imagePath.value;
  set imagePath(String value) => this._imagePath.value = value;


  Rx<bool> _isPasswordHidden = true.obs;
  bool get isPasswordHidden => this._isPasswordHidden.value;
  set isPasswordHidden(bool value) => this._isPasswordHidden.value = value;

  Rx<bool> _isConfirmPasswordHidden = true.obs;
  bool get isConfirmPasswordHidden => this._isConfirmPasswordHidden.value;
  set isConfirmPasswordHidden(bool value) => this._isConfirmPasswordHidden.value = value;

  Rx<String> _passwordError = ''.obs;
  String get passwordError => this._passwordError.value;
  set passwordError(String value) => this._passwordError.value = value;

  Rx<String> _confirmPasswordError = ''.obs;
  String get confirmPasswordError => this._confirmPasswordError.value;
  set confirmPasswordError(String value) => this._confirmPasswordError.value = value;


  TextEditingController firstName= TextEditingController();
  TextEditingController lastName= TextEditingController();
  TextEditingController phone= TextEditingController();
  TextEditingController password= TextEditingController();
  TextEditingController confirmPassword= TextEditingController();

  imgFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if(pickedFile!=null){
      File? imageFile = File(pickedFile.path);
      imagePath = imageFile.path;
      final bytes = Io.File(imageFile.path).readAsBytesSync();
      img64 = base64Encode(bytes);
      updateUserImage();
    }
  }

  imgFromCamera() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if(pickedFile!=null){
      File? imageFile = File(pickedFile.path);
      imagePath = imageFile.path;
      final bytes = Io.File(imageFile.path).readAsBytesSync();
      img64 = base64Encode(bytes);
      updateUserImage();
    }
  }

  void showPicker(BuildContext context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                    contentPadding: const EdgeInsets.only(top: 15, left: 20,right: 20),
                    visualDensity: const VisualDensity(horizontal: -4, vertical: 0),
                    leading: const Icon(Icons.photo_library),
                    title: Text(
                      'select_image_from_gallery'.tr,
                      style:const TextStyle(fontSize: 15),
                    ),
                    onTap: () {
                      imgFromGallery();
                      Navigator.of(context).pop();
                    }),
                ListTile(
                  contentPadding: const EdgeInsets.only(bottom: 15, left: 20,right: 20),
                  visualDensity: const VisualDensity(horizontal: -4, vertical: 0),
                  leading: const Icon(Icons.photo_camera),
                  title:  Text(
                    'select_image_from_camera'.tr,
                    style:const TextStyle(fontSize: 15),
                  ),
                  onTap: () {
                    imgFromCamera();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        });
  }

  void updateUserImage()async {
    int startIndex = imagePath.lastIndexOf('/');
    String imageName = imagePath.substring(startIndex+1, imagePath.length);
    ResponseModel response;
    response = await dataController.postData(
      url: API.profileUpdateImage,
      body: {
        "user_id": appController.user.id.toString(),
        "filename": imageName,
        "image": img64
      }
    );
    if(response.result??false){
      imagePath = response.data['path'];
      appController.user.avatarOriginal.value = response.data['path'];
      appController.setUser(appController.user);
      appController.showToast(Get.context!, message: response.message!,status: ToastStatus.success);
    }else{
      appController.showToast(Get.context!, message: response.message!);
    }
  }

  void updateUserData()async {
    ResponseModel response;
    response = await dataController.postData(
      url: API.profileUpdateData,
      body: {
        'first_name': firstName.text,
        'last_name': lastName.text,
        'phone': phone.text,
        'password': password.text,
        'country_code': country.value==null?null:country.value!.phoneCode,
      }
    );
    if(response.result??false){
      appController.user.firstName.value = firstName.text;
      appController.user.lastName.value = lastName.text;
      appController.user.getFullName();
      appController.user.phone = phone.text;
      appController.user.countryCode = country.value?.phoneCode??null;
      appController.user.isoCode = country.value?.isoCode??null;
      print('appController.user.isoCtryode ${appController.user.isoCode}');
      print('appController.user.countryCode ${appController.user.countryCode}');
      Get.back();
      appController.setUser(appController.user);
      appController.showToast(Get.context!, message: response.message!,status: ToastStatus.success);
    }else{
      Get.back();
      appController.showToast(Get.context!, message: response.message!);
    }
  }


  resetPassword(){
    if(!validateForm()){
      Get.back();
      return;
    };
    updateUserData();
  }

  bool validateForm(){
    if(password.text.isEmpty||confirmPassword.text.isEmpty){
      confirmPasswordError = Validator.notNullValidation(confirmPassword.text)??'';
      passwordError = Validator.notNullValidation(password.text)??'';
      return false;
    }else if(!Validator.checkIfPasswordAndConfirmEqual(password.text,confirmPassword.text)){
      print('in second condition');
      confirmPasswordError ='';
      passwordError = Validator.passwordAndConfirmEqual(password.text,confirmPassword.text)??'';
      print('passwordError $passwordError');
      return false;
    }
    return true;
  }

  @override
  void onInit() async {
    super.onInit();
    firstName.text = appController.user.firstName.value;
    lastName.text = appController.user.lastName.value;
    phone.text = appController.user.phone??'';
    imagePath = '${appController.user.avatarOriginal.value}';
    country.value = appController.user.countryCode==null?null:Country(
        isoCode: appController.user.isoCode??'',
        phoneCode: appController.user.countryCode??'',
        iso3Code: '',
        name: ''
    );
  }

  @override
  void onClose() {
    firstName.dispose();
    lastName.dispose();
    phone.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.onClose();
  }
}