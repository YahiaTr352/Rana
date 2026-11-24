import 'package:rana/core/style/decorations.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/account/controllers/profile_controller.dart';
import '../../../../core/style/style.dart';

class AccountOrdersSectionWidget extends StatelessWidget {
  const AccountOrdersSectionWidget();

  @override
  Widget build(BuildContext context) {
    ProfileController controller = Get.find();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ItemWidget(
              value: controller.globalController.countersLoading?'00':controller.globalController.counters.cartItemCount.toString(),
              title: 'cart'.tr,
              onTap: (){}
          ),
          const SizedBox(
            width: 10,
          ),
          ItemWidget(
              value: controller.globalController.countersLoading?'00':controller.globalController.counters.wishListItemCount.toString(),
              title: 'favorite'.tr,
              onTap: (){}
          ),
          const SizedBox(
            width: 10,
          ),
          ItemWidget(
              value: controller.globalController.countersLoading?'00':controller.globalController.counters.orderCount.toString(),
              title: 'ordered'.tr,
              onTap: (){}
          ),
        ],
      ),
    );
  }
}


class ItemWidget extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;
  const ItemWidget({required this.value,required this.onTap,required this.title});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: AppDecorations.borderedDecoration(0,AppStyle.blackTextColor, AppStyle.whiteColor),
          padding: const EdgeInsets.symmetric(horizontal: 8,vertical: 12),
          child: Column(
            children: [
              Text(
                value,
                style: Get.theme.textTheme.titleMedium!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium
                ),
              ),
              const SizedBox(height: 6,),
              Text(
                title,
                style: Get.theme.textTheme.bodyLarge!.copyWith(
                    color: AppStyle.boldGreyTextColor,
                    fontWeight: AppFontWeight.medium
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
