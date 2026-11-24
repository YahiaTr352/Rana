import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';

class TotalPriceWidget extends StatelessWidget {
  final String price;
  final bool isLoading;
  const TotalPriceWidget({required this.price,required this.isLoading,});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: AppDecorations.fillDecoration(0, AppStyle.whiteBackgroundColor),
      padding: EdgeInsets.symmetric(horizontal: 15),
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'total amount'.tr,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.secondaryColor,),
          ),
          isLoading?SkeletonWidget(
            width: 70,
            height: 25,
            radius: 0,
            margin: EdgeInsetsDirectional.only(top: 50),
          ):Text(
            '${price}',
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: AppStyle.primaryColor,fontWeight: AppFontWeight.medium),
          ),
        ],
      ),
    );
  }
}
