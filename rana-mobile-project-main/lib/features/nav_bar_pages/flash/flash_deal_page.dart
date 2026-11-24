import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/error_widget.dart';
import 'package:rana/features/nav_bar_pages/flash/flash_controller.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/style/style.dart';
import '../nav_bar/controller.dart';
import 'shimmer/flash_deal_shimmer.dart';
import 'widgets/flash_deal_list_item_widget.dart';

class FlashDealPage extends StatelessWidget {

  NavBarController navBarController = Get.find();

  @override
  Widget build(BuildContext context) {
    FlashController controller = Get.put(FlashController());
    return RefreshIndicator(
      onRefresh: ()async=> controller.loadFlashDeals(),
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            AppBarNavBar(
              centerWidget: Text(
                'Flash Deal'.tr,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: AppStyle.blackTextColor,
                    fontWeight: AppFontWeight.medium
                ),
              ),
              leadingIcon: const SizedBox(width: 35,height: 35,),
              trailingIcon: const SizedBox(width: 30,height: 30,),
              leadingOnTap: (){},
              trailingOnTap: (){},
            ),
            const SizedBox(height: 10,),
            Expanded(
              child: Obx(() {
                if(!controller.dealsLoading&&controller.deals.isEmpty){
                  return AppErrorWidget(
                    error: 'No Flash Offer Until Now'.tr,
                    onTap: ()=> controller.loadFlashDeals(),
                  );
                }
                return SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: AnimationLimiter(
                    child: ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.dealsLoading?6:controller.deals.length,
                      padding: EdgeInsets.only(left: 16, right: 16, bottom: 10),
                      shrinkWrap: true,
                      clipBehavior: Clip.none,
                      itemBuilder: (context, index) {
                        return ItemAnimation(
                          index: index,
                          elementCount: controller.dealsLoading?6:controller.deals.length,
                          child: controller.dealsLoading?FlashDealShimmer():FlashDealListItemWidget(flashDeal: controller.deals[index]),
                        );
                      },
                      separatorBuilder: (context,index){
                        return SizedBox(
                          height: 20,
                        );
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
