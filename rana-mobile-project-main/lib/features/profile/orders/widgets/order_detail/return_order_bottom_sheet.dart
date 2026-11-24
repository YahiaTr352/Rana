import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/loading.dart';
import 'package:rana/features/products/widgets/filter/price_item_widget.dart';
import 'package:rana/features/profile/orders/controllers/order_detail_controller.dart';


void showReturnOrderBottomSheet(BuildContext context) async {
  showModalBottomSheet(
    context: context,
    enableDrag: true,
    isScrollControlled: true,
    builder: (context) {
      return ReturnOrderBottomSheet();
    },
  );
}

class ReturnOrderBottomSheet extends StatelessWidget {
  const ReturnOrderBottomSheet();

  @override
  Widget build(BuildContext context) {
    OrderDetailController controller = Get.find();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
            color: AppStyle.whiteColor,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(25),
              topLeft: Radius.circular(25),
            )
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 8,horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25,),
              Text(
                'Returned products'.tr,
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: AppStyle.primaryColor,fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10,),
              Text(
                'Select the products you want to return'.tr,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.greyColor),
              ),
              const SizedBox(height: 15,),
              for(int index=0;index< controller.items.length;index++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Obx(
                          ()=> Padding(
                            padding: const EdgeInsets.all(12),
                            child: SizedBox(
                              height: 15,
                              width: 15,
                              child: Checkbox(
                                value: controller.ids[index]== controller.items[index].id,
                                onChanged: (bool? value) {
                                  if(controller.ids[index]== controller.items[index].id){
                                    controller.removeProductFromIds(index);
                                  }else{
                                    controller.addProductToIds(index,controller.items[index].id);
                                  }
                                },
                              ),
                            ),
                          )
                      ),

                      CachedImageWidget(
                        imageUrl: controller.items[index].image,
                        width: 65,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(width: 10,),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text(
                                controller.items[index].category,
                                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: AppStyle.lightGreyTextColor
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6,),
                              Text(
                                controller.items[index].productName,
                                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                  color: AppStyle.blackTextColor,
                                  fontWeight: AppFontWeight.medium,
                                  height: 1.8,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4,),
                              Text(
                                controller.items[index].quantity.toString(),
                                style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.primaryColor,),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ],
                  ),
                ),
              const SizedBox(width: 10,),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  'result'.tr,
                  style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                ),
              ),
              SizedBox(height: 6),
              Obx(
                    ()=> TextFormField(
                  controller: controller.noteController,
                  validator: Validator.notNullValidation,
                  decoration: InputDecoration(
                      hintText: "Your Email".tr,
                      errorText: controller.noteError.isNotEmpty?controller.noteError:null
                  ),
                ),
              ),

              const SizedBox(height: 20,),

            AppButton(
                text: "Return Order".tr,
                withLoading: false,
                enabled: true,fillColor: Colors.red,
                onTap: () async {
                  if(controller.noteController.text.isEmpty){
                    controller.noteController.text.isEmpty?controller.noteError = 'This Filed is required'.tr:null;


                  }else{
                    Loading.overlayLoading();

                    controller.returnOrder(context);}},
                margin: EdgeInsets.zero,
              ),
              const SizedBox(height: 25,),
            ],
          ),
        ),
      ),
    );
  }
}
