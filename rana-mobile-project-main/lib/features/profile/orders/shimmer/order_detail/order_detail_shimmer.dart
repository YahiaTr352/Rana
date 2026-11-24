import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/shimmer/product_detail/product_list_item_shimmer.dart';

class OrderDetailShimmer extends StatelessWidget {
  const OrderDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: Get.width,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListView.separated(
                itemCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context,index){
                  return ItemAnimation(
                    index: index,
                    elementCount: 3,
                    child:ProductListItemShimmer(),
                  );
                },
                separatorBuilder: (context,index){
                  return const SizedBox(height: 15,);
                },
              ),
              SkeletonWidget(
                width: 50,
                height: 10,
                radius: 0,
              ),
              const SizedBox(
                height: 15,
              ),
              ListView.separated(
                itemCount: 4,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context,index){
                  return Row(
                    children: [
                      SkeletonWidget(width: 12,height: 12,radius: 0,),
                      const SizedBox(width: 15,),
                      SkeletonWidget(
                        width: 200,
                        height: 10,
                        radius: 0,
                      ),
                    ],
                  );
                },
                separatorBuilder: (context,index){
                  return const SizedBox(height: 15,);
                },
              ),
              const SizedBox(
                height: 15,
              ),
              Divider(
                color: AppStyle.dividerColor.withOpacity(0.5),
              ),
              Text(
                'price details'.tr,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.blackTextColor),
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  Text(
                    'subtotal:'.tr,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.secondaryColor),
                  ),
                  SkeletonWidget(
                    width: 50,
                    height: 10,
                    radius: 0,
                  ),
                  const SizedBox(width: 25,),
                  SkeletonWidget(
                    width: 50,
                    height: 10,
                    radius: 0,
                  ),
                ],
              ),
              const SizedBox(height: 15,),
              Row(
                children: [
                  Text(
                    'shipment:'.tr,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.secondaryColor),
                  ),
                  const SizedBox(width: 25,),
                  SkeletonWidget(
                    width: 50,
                    height: 10,
                    radius: 0,
                  ),
                ],
              ),
              Divider(color: AppStyle.dividerColor.withOpacity(0.4),height: 20,),
              Row(
                children: [
                  Text(
                    'Grand Total:'.tr,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.blackTextColor),
                  ),
                  const SizedBox(width: 25,),
                  SkeletonWidget(
                    width: 50,
                    height: 10,
                    radius: 0,
                  ),
                ],
              ),
              const SizedBox(height: 20,),
              SkeletonWidget(
                height: 50,
                radius: 0,
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
