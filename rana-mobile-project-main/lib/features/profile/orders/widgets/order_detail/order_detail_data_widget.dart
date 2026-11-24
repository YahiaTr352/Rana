import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/features/profile/orders/controllers/order_detail_controller.dart';
import 'package:rana/features/profile/orders/widgets/order_detail/order_main_data_widget.dart';
import 'package:rana/features/profile/orders/widgets/order_detail/return_order_bottom_sheet.dart';
import 'order_price_data_widget.dart';

class OrderDetailDataWidget extends StatelessWidget {
  const OrderDetailDataWidget();

  @override
  Widget build(BuildContext context) {
    OrderDetailController controller = Get.find();
    return Column(
      children: [
        const OrderMainDataWidget(),
        const SizedBox(height: 25,),
        OrderPriceDataWidget(),
        const SizedBox(height: 10,),
        Visibility(
          visible: controller.purchaseDetail.paymentStatusString=='Paid'&&controller.purchaseDetail.deliveryStatus=='delivered',
          child: Padding(
            padding: const EdgeInsets.only(left: 20,right: 20,bottom: 10),
            child: AppButton(
              text: "Re Order".tr,
              withLoading: true,
              enabled: true,
              onTap: () async => controller.reOrder(context),
              margin: EdgeInsets.zero,
            ),
          ),
        ),
        Visibility(
          visible: true,
          // visible: controller.purchaseDetail.paymentStatusString=='Paid'&&controller.purchaseDetail.deliveryStatus=='delivered',
          child: Padding(
            padding: const EdgeInsets.only(left: 20,right: 20,bottom: 10),
            child: AppButton(
              text: "Return Order".tr,
              withLoading: false,
              enabled: true,fillColor: Colors.red,
              onTap: () async => showReturnOrderBottomSheet(context),
              margin: EdgeInsets.zero,
            ),
          ),
        ),
        Visibility(
          visible: controller.purchaseDetail.paymentStatusString!='Paid',
          child: Padding(
            padding: const EdgeInsets.only(left: 20,right: 20,bottom: 10),
            child: AppButton(
              text: "Re Pay".tr,
              withLoading: true,
              enabled: true,
              onTap: () async => controller.rePayOrder(context),
              margin: EdgeInsets.zero,
              fillColor: AppStyle.redColor.withOpacity(0.9),
              borderColor: AppStyle.redColor.withOpacity(0.9),
            ),
          ),
        ),
      ],
    );
  }
}
