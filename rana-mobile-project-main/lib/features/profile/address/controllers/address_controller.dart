import 'package:dio/dio.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/pagination/controller.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/profile/address/add_edit_address_page.dart';
import 'package:rana/features/profile/address/models/address_model.dart';
import 'package:get/get.dart';

class AddressController extends GetxController{
  DataController dataController = Get.find();
  AppController appController = Get.find();


  RxString _selectedValue =''.obs;
  get selectedValue => this._selectedValue.value;
  set selectedValue(value) => this._selectedValue.value = value;

  Future<ResponseModel> loadAddressData(int page, CancelToken cancel) async =>
      await dataController.getData(
        url: API.getAddress,
        param: {
          'page': page
        },
        cancel: cancel,
      );

  changeSelectedAddress(AddressModel address){
    print('address.setDefault ${address.setDefault}');
    if(address.setDefault==1){
      shipmentOnTap(address.id.toString());
    }
  }

  shipmentOnTap(String addressId){
    selectedValue = addressId;
  }


  RxBool deleteLoading = false.obs;

  void deleteAddressData(AddressModel addressModel,int id,int index) async {
    deleteLoading.value= true;
    addressModel.deleteLoading.value=true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.deleteAddress+id.toString(),
    );
    if(response.result??false){
      deleteLoading.value= false;
      addressModel.deleteLoading.value=false;
      appController.showToast(Get.context!, message: response.message!,status: ToastStatus.success);
      Get.find<PaginationController<AddressModel>>(tag: ControllersTags.addressListTag).data.removeAt(index);
    }else{
      deleteLoading.value= false;
      addressModel.deleteLoading.value=false;
      appController.showToast(Get.context!, message: response.message!,);
    }
  }

  navigateToAddAddress()async{
    await Nav.to(Pages.addAddress)?.then((value) =>
        value?Get.find<PaginationController<AddressModel>>(tag: ControllersTags.addressListTag).refreshData():null);
  }

  navigateToEditAddress(AddressModel address)async{
    Get.to(AddEditAddressPage(addressModel: address,))?.then((value) => value?Get.find<PaginationController<AddressModel>>(tag: ControllersTags.addressListTag).refreshData():null);
  }


  setAddressDefault() async {
    if(selectedValue=='') return;
    await dataController.postData(
      url: API.makeAddressDefault,
      body: {
        'id' : int.tryParse(selectedValue),
      }
    );
  }

  @override
  void onInit() async {
    super.onInit();
    // loadAddressData();
  }

  @override
  void onClose() async {
    setAddressDefault();
    super.onClose();
  }

}