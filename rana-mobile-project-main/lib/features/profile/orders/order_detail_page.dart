import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/shimmer/product_detail/product_list_item_shimmer.dart';
import 'package:rana/features/profile/orders/controllers/order_detail_controller.dart';
import 'package:rana/features/profile/orders/shimmer/order_detail/order_detail_shimmer.dart';
import 'widgets/order_detail/order_detail_data_widget.dart';
import '../../nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'widgets/order_detail/order_detail_item_widget.dart';

class OrderDetailPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    OrderDetailController controller = Get.put(OrderDetailController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'order details'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium
              ),
            ),
            trailingIcon: SizedBox(width: 35,height: 35,),
            leadingIcon: Icon(Icons.arrow_back),
            trailingOnTap: () {},
            leadingOnTap: () {Get.back();},
          ),
          const SizedBox(height: 10,),
          Obx(
              ()=> controller.detailLoading?Expanded(child: OrderDetailShimmer()):Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimationLimiter(
                        child: Obx(
                            ()=> ListView.separated(
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: controller.itemsLoading?3:controller.items.length,
                              shrinkWrap: true,
                              padding: EdgeInsets.only(bottom: 10),
                              clipBehavior: Clip.none,
                              itemBuilder: (context,index){
                                return ItemAnimation(
                                  index: index,
                                  elementCount: controller.itemsLoading?3:controller.items.length,
                                  child: controller.itemsLoading?
                                  ProductListItemShimmer():
                                  OrderDetailItemWidget(
                                    itemModel: controller.items[index],
                                  ),
                                );
                              },
                              separatorBuilder: (context,index){
                                return const SizedBox(height: 15,);
                              },
                            ),
                        )
                      ),
                      const SizedBox(height: 10,),
                      OrderDetailDataWidget()
                    ],
                  ),
                ),
              )
          )

        ],
      ),
    );
  }
}
