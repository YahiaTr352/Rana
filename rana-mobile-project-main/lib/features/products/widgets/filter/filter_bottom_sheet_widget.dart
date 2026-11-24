import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/features/products/controllers/products_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterBottomSheetWidget extends StatelessWidget {
  final String? id;
  const FilterBottomSheetWidget({required this.id});

  @override
  Widget build(BuildContext context) {
    productsController controller = Get.find(tag: id!=null?id:null);
    return Container(
      decoration: AppDecorations.shadowDecoration(AppStyle.whiteColor, AppStyle.dividerColor.withOpacity(0.15), 5),
      padding: EdgeInsets.symmetric(horizontal: 25),
      width: Get.width,
      height: 80,
      child: Obx(
          ()=> Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: AppButton(
                  text: "CLEAR".tr,
                  onTap: ()async => controller.clearFilter(),
                  margin: EdgeInsets.zero,
                  enabled: true,
                  withLoading: false,
                  radius: 0,
                  fillColor: controller.isFilterAndClearValid?AppStyle.secondaryColor:AppStyle.secondaryColor.withOpacity(0.5),
                  borderColor: controller.isFilterAndClearValid?AppStyle.secondaryColor:AppStyle.secondaryColor.withOpacity(0.5),
                  textColor: controller.isFilterAndClearValid?AppStyle.blackTextColor:AppStyle.blackTextColor.withOpacity(0.5),
                ),
              ),
              const SizedBox(width: 8,),
              Expanded(
                child: AppButton(
                  text: "Apply".tr,
                  onTap: ()async => controller.applyFilter(),
                  margin: EdgeInsets.zero,
                  enabled: true,
                  withLoading: false,
                  radius: 0,
                  fillColor: controller.isFilterAndClearValid?AppStyle.primaryColor:AppStyle.primaryColor.withOpacity(0.7),
                  borderColor: controller.isFilterAndClearValid?AppStyle.primaryColor:AppStyle.primaryColor.withOpacity(0.7),
                  textColor: controller.isFilterAndClearValid?AppStyle.whiteColor:AppStyle.whiteColor.withOpacity(0.8),
                ),
              ),
            ],
          ), 
      )
    );
  }
}
