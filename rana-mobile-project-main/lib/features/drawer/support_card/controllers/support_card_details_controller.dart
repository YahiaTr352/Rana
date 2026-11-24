import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData,MultipartFile;
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/features/drawer/support_card/models/support_card_replay_model.dart';

class SupportCardDetailController extends GetxController{

  DataController dataController = Get.find();
  AppController appController = Get.find();
  late String id;


  RxList<SupportCardReplayModel> _replays = RxList<SupportCardReplayModel>([]);
  List<SupportCardReplayModel> get replays => this._replays;
  set replays(List<SupportCardReplayModel> value) => this._replays.value = value;


  RxBool _replaysLoading = false.obs;
  get replaysLoading => this._replaysLoading.value;
  set replaysLoading(value) => this._replaysLoading.value = value;


  ///add new replay
  TextEditingController fieldController = TextEditingController();
  final ImagePicker picker = ImagePicker();
  File? imageFile;

  imgFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if(pickedFile!=null){
      imageFile = File(pickedFile.path);
    }
  }

  sendReplay()async{
    DateTime now = DateTime.now();
    SupportCardReplayModel supportReplay = SupportCardReplayModel(
        id: 0,
        name: appController.user.name.value,
        userId: appController.user.id,
        reply: fieldController.text,
        files: imageFile!=null?[imageFile!.path]:[],
        image: appController.user.avatarOriginal.value,
        // date: DateFormat('yyyy-MM-dd – kk:mm').format(now)
        date: "Just Now".tr
    );
    replays.insert(replays.length, supportReplay);
    var formData = FormData.fromMap({
      'ticket_id': id,
      'reply': fieldController.text,
    });
    if (imageFile != null) {
      formData.files.add(MapEntry('image', await MultipartFile.fromFile(imageFile!.path)));
    }
    await clearReplayData();
    print(formData.files);
    print(formData.fields);

    ResponseModel response;
    response = await dataController.postData(
      url: API.addNewReplay,
      body: formData
    );
    if(response.result??false){

    }else{
      replays.remove(supportReplay);
    }
  }

  clearReplayData(){
    fieldController.clear();
    imageFile = null;
  }

  ///load replays for card
  void loadSupportCardReplaysData() async {
    replays = [];
    replaysLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.getSupportCardReplays+id,
    );
    if(response.result??false){
      response.data["ticket_replies"]['data'].forEach((element) => replays.add(SupportCardReplayModel.fromJson(element)));
      replays = replays.reversed.toList();
      print('reversed');
      replaysLoading =false;
    }
  }

  bool showMessageDate(int index){
    if(index==replays.length-1){
      return true;
    }
    return replays[index].userId!=replays[index+1].userId;
  }

  @override
  void onInit() async {
    super.onInit();
    id = Get.arguments['id'];
    loadSupportCardReplaysData();
  }
}