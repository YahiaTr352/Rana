import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/products/products_list_page.dart';

import '../models/flash_deal_model.dart';
import 'flash_deal_timer_widget.dart';

class FlashDealListItemWidget extends StatelessWidget {
  final FlashDealModel flashDeal;
  const FlashDealListItemWidget({required this.flashDeal});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: ()=> Get.to(ProductsListPage(
        id: flashDeal.id.toString(),
        type: 'flash',
      ),arguments: [{'type': 'flash','id': flashDeal.id.toString()}],preventDuplicates: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              CachedImageWidget(
                imageUrl: flashDeal.banner,
                width: double.infinity,
                height: Get.height*0.25,
                fit: BoxFit.cover,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'herry up flash'.trParams({
                       'discount': '20'
                      })!,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.primaryColor),
                    ),
                    const SizedBox(height: 8,),
                    Text(
                      'deals of the day'.tr,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 10,),
          Text(
            'flash deal name'.trParams({
              'name': flashDeal.title
            })!,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: AppFontWeight.medium,color: AppStyle.boldGreyTextColor),
          ),

          const SizedBox(height: 10,),
          FlashDealTimerWidget(
            diffDays: flashDeal.days,
            diffHours: flashDeal.hours,
            diffMin: flashDeal.minutes,
            diffSeconds: flashDeal.seconds,
          ),
        ],
      ),
    );
  }
}
