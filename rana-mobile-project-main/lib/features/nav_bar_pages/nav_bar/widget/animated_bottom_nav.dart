import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/role.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/global_controller.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/widget/bottom_nav_item.dart';
import 'package:rana/core/style/assets.gen.dart';

class AnimatedBottomNav extends StatelessWidget {
  final int? currentIndex;
  final Function(int)? onChange;

  const AnimatedBottomNav({Key? key, this.currentIndex, this.onChange})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    GlobalController controller = Get.find();
    AppController appController = Get.find();
    return Container(
      height: 65,
      decoration: BoxDecoration(
        color: AppStyle.whiteColor,
        boxShadow: AppStyle.boxShadow16,
      ),
      padding: EdgeInsets.symmetric(horizontal: 10,vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
                onTap: () => onChange!(0),
                child: Assets.logoWithoutName.image(width: 45,height: 45),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => onChange!(1),
              child: BottomNavItem(
                icon: Assets.icons.loveOutlineIcon.path,
                title: "favorite".tr,
                isActive: currentIndex == 1,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                InkWell(
                  onTap: () => onChange!(2),
                  child: BottomNavItem(
                    icon: Assets.icons.shoppingBag.path,
                    title: "cart".tr,
                    isActive: currentIndex == 2,
                  ),
                ),
                Visibility(
                  visible: appController.role!=Role.guest,
                  child: Obx(
                      ()=> controller.countersLoading?SizedBox():PositionedDirectional(
                        top: 5,
                        start: 25,
                        child: CircleAvatar(
                          backgroundColor: AppStyle.primaryColor,
                          radius: 8,
                          child: Text((controller.counters?.cartItemCount??0).toString(),
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.whiteColor),
                          ),
                        ),
                      ),
                  ),
                )
              ],
            )
          ),

          Expanded(
            child: InkWell(
              onTap: () => onChange!(3),
              child: BottomNavItem(
                icon: Assets.icons.flash.path,
                title: "Flash Deal".tr,
                isActive: currentIndex == 3,
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => onChange!(4),
              child: BottomNavItem(
                icon: Assets.icons.profile.path,
                title: "Profile".tr,
                isActive: currentIndex == 4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
