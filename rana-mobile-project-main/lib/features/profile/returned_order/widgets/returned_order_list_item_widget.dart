import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/profile/orders/order_detail_page.dart';
import 'package:rana/features/profile/orders/widgets/orders/order_data_widget.dart';
import 'package:rana/features/profile/returned_order/returned_order_detail_page.dart';
import '../models/returned_order_model.dart';

class ReturnedOrderListItemWidget extends StatelessWidget {
  final ReturnedOrderModel returnedOrderModel;
  const ReturnedOrderListItemWidget({required this.returnedOrderModel});

  @override
  Widget build(BuildContext context) {
    AppController controller = Get.find();
    return InkWell(
      onTap: (){Get.to(ReturnedOrderDetailPage(),arguments: {'id': returnedOrderModel.id});},
      // onTap: (){},
      child: Container(
        decoration: BoxDecoration(
          color: AppStyle.whiteColor,
          boxShadow: [
            BoxShadow(
                color: AppStyle.greyColor.withOpacity(0.04),
                spreadRadius: 10,
                blurRadius: 10
            )
          ]
        ),
        padding: EdgeInsets.symmetric(horizontal: 10,vertical: 12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: OrderDataWidget(
                    title: 'order code'.tr,
                    value: '#${returnedOrderModel.code}',
                      crossAxisAlignment: CrossAxisAlignment.start,
                      textAlign: TextAlign.start,
                      style:Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.primaryColor,fontWeight: AppFontWeight.bold)
                  ),
                ),

                Expanded(
                  child: OrderDataWidget(
                    title: 'order date'.tr,
                    value: returnedOrderModel.date,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15,),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: OrderDataWidget(
                    title: 'Products Count'.tr,
                    value: returnedOrderModel.productsCount.toString(),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    textAlign: TextAlign.start,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      color: AppStyle.lightBlackColor,
                      fontWeight:  AppFontWeight.regular,
                    ),
                  )
                ),
                Expanded(
                  child: OrderDataWidget(
                    title: 'status'.tr,
                    value: returnedOrderModel.status,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
                  ),
                ),
                Expanded(
                  child: OrderDataWidget(
                    title: 'total amount'.tr,
                    value: controller.getPriceAfterCurrency(returnedOrderModel.total),
                    crossAxisAlignment: CrossAxisAlignment.end,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.primaryColor,fontWeight: AppFontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
