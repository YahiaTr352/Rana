import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shipment/shipment_page.dart';

class CartBottomSheetWidget extends StatelessWidget {
  const CartBottomSheetWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.shadowDecoration(AppStyle.whiteColor, AppStyle.dividerColor.withOpacity(0.15), 5),
      padding: EdgeInsets.symmetric(horizontal: 25),
      width: Get.width,
      height: 80,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: AppButton(
              text: "UPDATE CART".tr,
              onTap: ()async {},
              margin: EdgeInsets.zero,
              enabled: false,
              withLoading: false,
              fillColor: AppStyle.secondaryColor,
              borderColor: AppStyle.secondaryColor,
              textColor: AppStyle.blackTextColor,
            ),
          ),
          const SizedBox(width: 8,),
          Expanded(
            flex: 2,
            child: AppButton(
              text: "PROCEED TO SHIPPING".tr,
              onTap: ()async {Get.to(ShipmentPage());},
              margin: EdgeInsets.zero,
              enabled: true,
              withLoading: false,
            ),
          ),
        ],
      ),
    );
  }
}
