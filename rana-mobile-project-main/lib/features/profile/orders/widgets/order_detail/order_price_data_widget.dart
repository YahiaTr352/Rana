
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/product_detail/widgets/product_detail_widgets/detail_item_widget.dart';
import 'package:rana/features/profile/orders/controllers/order_detail_controller.dart';

class OrderPriceDataWidget extends StatelessWidget {
  const OrderPriceDataWidget();

  @override
  Widget build(BuildContext context) {
    OrderDetailController controller = Get.find();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'price details'.tr,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.blackTextColor),
          ),
          const SizedBox(height: 18,),
          DetailItemWidget(
            firstText: 'subtotal:'.tr,
            secondText: controller.appController.getPriceAfterCurrency(controller.purchaseDetail.subtotal),
            space: 20,
            isVisible: controller.purchaseDetail.subtotal!=0,
          ),
          const SizedBox(height: 15,),
          DetailItemWidget(
            firstText: 'shipment:'.tr,
            secondText: controller.appController.getPriceAfterCurrency(controller.purchaseDetail.shippingCost),
            space: 20,
            isVisible: true,
          ),
          const SizedBox(height: 15,),
          DetailItemWidget(
            firstText: 'tax:'.tr,
            secondText: controller.appController.getPriceAfterCurrency(controller.purchaseDetail.tax),
            space: 20,
            isVisible: true,
          ),
          const SizedBox(height: 15,),
          DetailItemWidget(
            firstText: 'coupon discount:'.tr,
            secondText: controller.appController.getPriceAfterCurrency(controller.purchaseDetail.couponDiscount),
            space: 20,
            isVisible: true,
          ),

          Divider(color: AppStyle.dividerColor.withOpacity(0.4),height: 20,),
          Row(
            children: [
              Text(
                'grand total:'.tr,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.blackTextColor),
              ),
              const SizedBox(width: 25,),
              Text(
                controller.appController.getPriceAfterCurrency(controller.purchaseDetail.grandTotal),
                style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.primaryColor),
              ),
            ],
          ),
          Divider(color: AppStyle.dividerColor.withOpacity(0.4),height: 20,),
        ],
      ),
    );
  }
}
