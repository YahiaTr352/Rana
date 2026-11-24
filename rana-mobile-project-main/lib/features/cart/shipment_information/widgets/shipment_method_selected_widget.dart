import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/cart/cart_summary/cart_summary_controller.dart';
import 'package:rana/features/cart/shipment_information/shipping_information_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ShipmentMethodSelectedWidget extends StatelessWidget {
  const ShipmentMethodSelectedWidget();
  @override
  Widget build(BuildContext context) {
    ShippingInformationController controller = Get.find();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Delivery Type'.tr,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: AppStyle.blackTextColor, fontWeight: FontWeight.bold),
          ),
          const SizedBox(
            height: 15,
          ),
          Obx(() => ListView.separated(
                itemCount: controller.shipmentMethodLoading
                    ? 2
                    : controller.shipmentMethods.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return controller.shipmentMethodLoading
                      ? SkeletonWidget(
                          height: 60,
                          radius: 5,
                        )
                      : Obx(
                      ()=> InkWell(
                        onTap: (){
                          controller.shipmentOnTap(controller.shipmentMethods[index].value);
                        },
                        child: Container(
                          width: double.infinity,
                          decoration: AppDecorations.borderedDecoration(
                              5, controller.shipmentMethods[index].value==controller.selectedShipmentMethod.value?AppStyle.primaryColor:AppStyle.dividerColor, AppStyle.whiteColor),
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 15),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: Radio(
                                  value: controller.shipmentMethods[index].value,
                                  groupValue: controller.selectedShipmentMethod.value,
                                  onChanged: (val) => controller.shipmentOnTap,
                                  fillColor: MaterialStateColor.resolveWith(
                                        (Set<MaterialState> states) {
                                      if (states
                                          .contains(MaterialState.selected)) {
                                        return AppStyle.primaryColor;
                                      }
                                      return AppStyle.lightGreyColor;
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              CachedImageWidget(
                                imageUrl:
                                controller.shipmentMethods[index].logo,
                                width: 35,
                                height: 35,
                                // isCircular: true,
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                child: Text(
                                  controller.shipmentMethods[index].name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .copyWith(
                                      color: AppStyle.blackTextColor,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Text(
                                controller.appController.getPriceAfterCurrency(controller.dhlPrices[index]),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .copyWith(
                                    color: AppStyle.blackTextColor,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      )
                  );
                },
                separatorBuilder: (context, index) {
                  return const SizedBox(
                    height: 10,
                  );
                },
              ))
        ],
      ),
    );
  }
}
