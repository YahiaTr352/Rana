import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/nav_bar_pages/home/controllers/home_controller.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';


class HomeAppBarWidget extends StatelessWidget {
  const HomeAppBarWidget();

  @override
  Widget build(BuildContext context) {
    NavBarController controller = Get.find();
    HomePageController homeController = Get.find();
    return Padding(
      padding: EdgeInsets.only(top: Get.mediaQuery.viewPadding.top + 20,left: 15,right: 15),
      child: Row(
        children: [
          Assets.logoWithoutName.image(width: 55,height: 55),
          const SizedBox(width: 10,),
          Text(
            'welcome'.tr,
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              color: AppStyle.blackTextColor,
              fontWeight: AppFontWeight.medium
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: ()=> controller.openDrawer(),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Assets.icons.category.svg(),
            ),
          ),
          const SizedBox(width: 10,),
          InkWell(
            onTap: () => homeController.notificationOnTap(context),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Assets.icons.notifications.svg(),
            ),
          ),

        ],
      ),
    );
  }
}
