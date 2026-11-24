import 'package:get/get.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import 'package:rana/features/product_detail/product_details_page.dart';
import 'package:rana/features/products/products_list_page.dart';
import 'package:rana/features/profile/notifications/models/notification_model.dart';

class NotificationWidget extends StatelessWidget {
  final NotificationModel notificationModel;
  const NotificationWidget({required this.notificationModel});

  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: (){
        //  await Future.delayed(Duration(seconds: 3));
        if(notificationModel.itemType.contains('Product')) {
          Get.to(
              ProductDetailsPage(tag: notificationModel.item_type_id.toString()),
              arguments: {'endPoint': notificationModel.item_type_id.toString()});
        }else if(notificationModel.itemType.toString().contains('Category')){
          Get.to(ProductsListPage(
            id:notificationModel.item_type_id.toString(),
            type: 'category',
          ),arguments: [{'type':'category','id':notificationModel.item_type_id.toString()}],preventDuplicates: false);
        }else if(notificationModel.itemType.toString().contains('Coupon')){


          Nav.offAll(Pages.coupons);


        //  Nav.offAll(Pages.paymentDone,arguments: {"status":message.data['item_type'],"body":message.notification?.body,});
      }

    },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: AppStyle.notificationBackgroundColor,
            radius: 25,
            child: Assets.icons.notificatiionDrawer.svg(width: 16,height: 19),
          ),
          const SizedBox(width: 10,),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notificationModel.title,
                        style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10,),
                    Visibility(
                      visible: !notificationModel.isRead,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: CircleAvatar(
                          radius: 5,
                          backgroundColor: AppStyle.seenColor,
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 4,),
                Text(
                  notificationModel.text,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.greyTextColor.withOpacity(0.6)),
                ),
                const SizedBox(height: 10,),
                Text(
                  notificationModel.createdAt,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.greyTextColor.withOpacity(0.6)),
                ),
                Divider(height: 24,color: AppStyle.dividerColor.withOpacity(0.5),)
              ],
            ),
          )
        ],
      ),
    );
  }
}
