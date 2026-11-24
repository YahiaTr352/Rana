
import 'package:get/get.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'models/faq_model.dart';

class FAQController extends GetxController{

  DataController dataController = Get.find();
  AppController appController = Get.find();

  List<QAModel> qaList = [];
  RxBool _QALoading = false.obs;
  get QALoading => this._QALoading.value;
  set QALoading(value) => this._QALoading.value = value;

  void loadQAData() async {
    qaList = [];
    QALoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.getQA,
    );
    if(response.success){
      response.data["faqs"].forEach((element) => qaList.add(QAModel.fromJson(element)));
      QALoading =false;
    }
  }

  @override
  void onInit() async {
    super.onInit();
    loadQAData();
  }
}