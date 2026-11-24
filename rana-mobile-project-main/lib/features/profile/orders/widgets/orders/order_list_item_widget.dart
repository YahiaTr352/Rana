import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/profile/orders/models/purchase_model.dart';
import 'package:rana/features/profile/orders/order_detail_page.dart';
import 'order_data_widget.dart';

class OrderListItemWidget extends StatelessWidget {
  final PurchaseModel purchaseModel;
  const OrderListItemWidget({required this.purchaseModel});

  @override
  Widget build(BuildContext context) {
    AppController controller = Get.find();
    print('${purchaseModel.paymentStatusString}');
    return InkWell(
      onTap: (){Get.to(OrderDetailPage(),arguments: {'id': purchaseModel.id});},
      child: Container(
        decoration: BoxDecoration(
          color: AppStyle.whiteColor,
          border: Border.all(
            color: purchaseModel.paymentStatusString!='Paid'?AppStyle.redColor:Colors.transparent
          ),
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
                    value: '#${purchaseModel.code}',
                      crossAxisAlignment: CrossAxisAlignment.start,
                      textAlign: TextAlign.start,
                      style:Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.primaryColor,fontWeight: AppFontWeight.bold)
                  ),
                ),
                Expanded(
                  child: OrderDataWidget(
                    title: 'order date'.tr,
                    value: purchaseModel.date,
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
                    title: 'Payment status'.tr,
                    value: purchaseModel.paymentStatus.toString(),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    textAlign: TextAlign.start,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      color: purchaseModel.paymentStatusString=='Unpaid'? AppStyle.redColor:AppStyle.lightBlackColor,
                      fontWeight: purchaseModel.paymentStatusString=='Unpaid'? AppFontWeight.bold: AppFontWeight.regular,
                    ),
                  )
                ),
                Expanded(
                  child: OrderDataWidget(
                    title: 'Delivery Status'.tr,
                    value: purchaseModel.deliveryStatus,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
                  ),
                ),
                Expanded(
                  child: OrderDataWidget(
                    title: 'total amount'.tr,
                    value: controller.getPriceAfterCurrency(purchaseModel.grandTotal),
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
