import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/dialog_helper.dart';
import 'package:rana/core/widgets/loading_indecator_widget.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/product_detail/widgets/product_detail_widgets/detail_item_widget.dart';
import 'package:rana/features/profile/address/controllers/address_controller.dart';
import 'package:rana/features/profile/address/models/address_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class addressListItemWidget extends StatelessWidget {
  final AddressModel addressModel;
  final int index;
  const addressListItemWidget({required this.addressModel,required this.index});

  @override
  Widget build(BuildContext context) {
    AddressController controller = Get.find();
    return InkWell(
      onTap: () => controller.shipmentOnTap(addressModel.id.toString()),
      child: Container(
        decoration: AppDecorations.borderedDecoration(8,AppStyle.secondaryColor,Colors.transparent,borderWidth: 0.5),
        padding: EdgeInsets.symmetric(horizontal: 12,vertical: 15),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Obx(() => SizedBox(
                width: 18,
                height: 18,
                child: Radio(
                  value: addressModel.id.toString(),
                  groupValue: controller.selectedValue,
                  onChanged: (val) => controller.shipmentOnTap(val as String),
                  fillColor: MaterialStateColor.resolveWith(
                        (Set<MaterialState> states) {
                      if (states.contains(MaterialState.selected)) {
                        return AppStyle.primaryColor;
                      }
                      return AppStyle.lightGreyColor;
                    },
                  ),
                ),
              )),
              const SizedBox(width: 15,),
              Expanded(
                child: Column(
                  children: [
                    DetailItemWidget(
                      firstText: 'address:'.tr,
                      secondText: addressModel.address,
                      space: 20,
                      isVisible: addressModel.address.isNotEmpty,
                    ),
                    const SizedBox(height: 4,),
                    DetailItemWidget(
                      firstText: 'country:'.tr,
                      secondText: addressModel.countryName,
                      space: 20,
                      isVisible: addressModel.countryName.isNotEmpty,
                    ),
                    const SizedBox(height: 4,),
                    DetailItemWidget(
                      firstText: 'city:'.tr,
                      secondText: addressModel.cityName,
                      space: 20,
                      isVisible: addressModel.cityName.isNotEmpty,
                    ),
                    const SizedBox(height: 4,),
                    DetailItemWidget(
                      firstText: 'phone:'.tr,
                      secondText: addressModel.phone,
                      space: 20,
                      isVisible: addressModel.phone.isNotEmpty,
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: !controller.deleteLoading.value?()=> DialogHelper.showDialog(
                      title: "Delete Product".tr,
                      description: "Are sure you want to delete this product from your cart".tr,
                      titleActionFirst: 'Confirm'.tr,
                      titleActionSecond: 'Cancel'.tr,
                        onTapActionFirst: ()async {
                          controller.deleteAddressData(addressModel,addressModel.id, index);
                          Get.back();
                        },
                      onTapActionSecond: ()async => Get.back()
                    ):()=>
                      controller.appController.showToast(Get.context!, message: 'Please wait...'.tr,status: ToastStatus.warning),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: AppDecorations.circularBorderDecoration(AppStyle.secondaryColor),
                      child: Obx(
                          (){
                            if(addressModel.deleteLoading.value){
                              return Padding(
                                padding: const EdgeInsets.all(7),
                                child: CircularProgressIndicator(strokeWidth: 2,),
                              );
                            }else{
                              return Padding(
                                padding: const EdgeInsets.all(5),
                                child: Icon(Icons.delete_outline_rounded,size: 15,),
                              );
                            }
                          }
                      ),
                    ),
                  ),
                  const SizedBox(height: 8,),
                  InkWell(
                    onTap: ()=> controller.navigateToEditAddress(addressModel),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: AppDecorations.circularBorderDecoration(AppStyle.secondaryColor),
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Icon(Icons.edit,size: 15,),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
