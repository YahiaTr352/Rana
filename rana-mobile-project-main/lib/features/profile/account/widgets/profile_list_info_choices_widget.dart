import 'package:rana/core/routes.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class profileListInfoChoicesWidget extends StatelessWidget {
  const profileListInfoChoicesWidget();


  @override
  Widget build(BuildContext context) {
    NavBarController controller = Get.find();
    return Container(
      decoration: AppDecorations.shadowDecoration(AppStyle.whiteColor, AppStyle.greyColor.withOpacity(0.05),6),
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ItemWidget(
                image: Assets.icons.addressIcon.svg(color: AppStyle.blackTextColor,width: 20,height: 22),
                title: 'my address'.tr,
                onTap: ()=> Nav.to(Pages.address)
              ),
              ItemWidget(
                image: Assets.icons.orderIcon.svg(),
                title: 'my order'.tr,
                onTap: ()=> Nav.to(Pages.orders)
              ),
              ItemWidget(
                image: Assets.icons.loveOutlineIcon.svg(),
                title: 'favorite'.tr,
                onTap: ()=> controller.selectedIndex=1
              ),
            ],
          ),
          const SizedBox(height: 15,),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ItemWidget(
                  image: Assets.icons.notificationIcon.svg(),
                  title: 'notifications'.tr,
                  onTap: ()=> Nav.to(Pages.notifications)
              ),
              ItemWidget(
                  image: Assets.icons.cartIcon.svg(),
                  title: 'cart'.tr,
                  onTap: ()=> controller.selectedIndex=2
              ),
              ItemWidget(
                  image: Assets.icons.cancelOrderIcon.svg(width: 25,height: 25),
                  title: 'returned order'.tr,
                  onTap: ()=> Nav.to(Pages.returned_orders)
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ItemWidget extends StatelessWidget {
  final SvgPicture image;
  final String title;
  final VoidCallback onTap;
  const ItemWidget({required this.image,required this.onTap,required this.title});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              image,
              const SizedBox(height: 6,),
              Text(
                title,
                style: Get.theme.textTheme.bodySmall!.copyWith(color: AppStyle.blackTextColor),
                textAlign: TextAlign.center,
              )
            ],
          ),
        ),
      ),
    );
  }
}
