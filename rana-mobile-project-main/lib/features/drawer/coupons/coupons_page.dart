import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/drawer/faq/widgets/faq_list_item_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';

import 'coupons_controller.dart';
import 'widgets/coupon_list_item_widget.dart';

class CouponsPage extends StatelessWidget {
  const CouponsPage();

  @override
  Widget build(BuildContext context) {
    CouponsController controller = Get.put(CouponsController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              "All Coupons".tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium
              ),
            ),
            withTopPadding: true,
            trailingIcon: const SizedBox(),
            leadingIcon: Icon(Icons.arrow_back,color: AppStyle.blackTextColor,),
            trailingOnTap: () {},
            leadingOnTap: () => Get.back(),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Obx(
                      ()=> AnimationLimiter(
                    child: ListView.separated(
                      itemCount: controller.couponLoading?10:controller.couponList.length,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.only(top: 15,bottom: 20),
                      clipBehavior: Clip.none,
                      itemBuilder: (context,index){
                        return controller.couponLoading?
                        SkeletonWidget(height: 55,radius: 0,):
                        CouponListItemWidget(
                          coupon: controller.couponList[index],
                          appController: controller.appController,
                        );
                      },
                      separatorBuilder: (context,index){
                        return const SizedBox(height: 15,);
                      },
                    ),
                  )
              ),
            ),
          ),
        ],
      ),
    );
  }
}
