import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/cart/shipment/shipment_controller.dart';
import 'package:rana/features/product_detail/widgets/product_detail_widgets/detail_item_widget.dart';
import 'package:rana/features/profile/address/models/address_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ShipmentAddressListItemWidget extends StatelessWidget {
  final int index;
  final AddressModel addressModel;
  const ShipmentAddressListItemWidget({required this.addressModel,required this.index});

  @override
  Widget build(BuildContext context) {
    ShipmentController controller = Get.find();
    return InkWell(
      onTap: () => controller.shipmentOnTap(addressModel.id.toString()),
      child: Container(
        decoration: AppDecorations.borderedDecoration(
            0, AppStyle.secondaryColor, Colors.transparent,
            borderWidth: 0.5),
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  DetailItemWidget(
                    firstText: 'address:'.tr,
                    secondText: addressModel.address,
                    space: 20,
                    isVisible: addressModel.address.isNotEmpty,
                  ),
                  const SizedBox(
                    height: 4,
                  ),
                  DetailItemWidget(
                    firstText: 'city:'.tr,
                    secondText: addressModel.cityName,
                    space: 20,
                    isVisible: addressModel.cityName.isNotEmpty,
                  ),
                  const SizedBox(
                    height: 4,
                  ),
                  DetailItemWidget(
                    firstText: 'country:'.tr,
                    secondText: addressModel.countryName,
                    space: 20,
                    isVisible: addressModel.countryName.isNotEmpty,
                  ),
                  const SizedBox(
                    height: 4,
                  ),
                  DetailItemWidget(
                    firstText: 'phone:'.tr,
                    secondText: (addressModel.countryCode??'')+(addressModel.countryCode!=null?'-':'')+addressModel.phone,
                    space: 20,
                    isVisible: addressModel.phone.isNotEmpty,
                  ),
                ],
              ),
            ),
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
                ))
          ],
        ),
      ),
    );
  }
}
