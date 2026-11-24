import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SummaryShimmer extends StatelessWidget {
  const SummaryShimmer();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Total amount'.tr,
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
            color: AppStyle.blackTextColor,
            fontWeight: AppFontWeight.bold,
          ),
        ),
        const SizedBox(height: 20,),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Products price'.tr,
              style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
            ),
            SkeletonWidget(
              width: 100,
              height: 10,
              radius: 0,
            ),
          ],
        ),
        const SizedBox(height: 10,),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Shipment cost'.tr,
              style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
            ),
            SkeletonWidget(
              width: 100,
              height: 10,
              radius: 0,
            ),
          ],
        ),
        const SizedBox(height: 10,),
        Divider(
          height: 20,
          color: AppStyle.lightGreyColor,
        ),
        const SizedBox(height: 10,),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'With coupon'.tr,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                ),
                SkeletonWidget(
                  width: 100,
                  height: 10,
                  radius: 0,
                ),
              ],
            ),
            const SizedBox(height: 10,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Coupon code'.tr,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                ),
                SkeletonWidget(
                  width: 100,
                  height: 10,
                  radius: 0,
                ),
              ],
            ),
            const SizedBox(height: 10,),
            Divider(
              height: 20,
              color: AppStyle.lightGreyColor,
            ),
            const SizedBox(height: 10,),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tax'.tr,
              style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
            ),
            SkeletonWidget(
              width: 100,
              height: 10,
              radius: 0,
            ),
          ],
        ),
        const SizedBox(height: 10,),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total'.tr,
              style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
            ),
            SkeletonWidget(
              width: 100,
              height: 10,
              radius: 0,
            ),
          ],
        ),
      ],
    );
  }
}
