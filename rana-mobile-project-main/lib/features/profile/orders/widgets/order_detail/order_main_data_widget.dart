import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/icon_text_widget.dart';
import 'package:rana/features/profile/orders/controllers/order_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderMainDataWidget extends StatelessWidget {
  const OrderMainDataWidget();

  @override
  Widget build(BuildContext context) {
    OrderDetailController controller = Get.find();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: Get.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '#${controller.purchaseDetail.code}',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.blackTextColor),
            ),
            const SizedBox(
              height: 8,
            ),
            IconTextButtonWidget(
              text: '${controller.purchaseDetail.shippingAddress.country}, ${controller.purchaseDetail.shippingAddress.city}, ${controller.purchaseDetail.shippingAddress.address}',
              textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
              icon: Assets.icons.addressIcon.svg(color: AppStyle.lightGreyTextColor,width: 8,height: 11),
            ),
            IconTextButtonWidget(
              text: '${controller.purchaseDetail.date}',
              textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
              icon: Assets.icons.calenderIcon.svg(color: AppStyle.lightGreyTextColor,width: 8,height: 11),
            ),
            IconTextButtonWidget(
              text: '${controller.purchaseDetail.deliveryStatus}',
              textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
              icon: Assets.icons.shoppingBag.svg(color: AppStyle.lightGreyTextColor,width: 8,height: 11),
            ),
            IconTextButtonWidget(
              text: '${controller.purchaseDetail.paymentStatus}',
              textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
              icon: Assets.icons.walletIcon.svg(color: AppStyle.lightGreyTextColor,width: 8,height: 11),
            ),
            Divider(
              color: AppStyle.dividerColor.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}
