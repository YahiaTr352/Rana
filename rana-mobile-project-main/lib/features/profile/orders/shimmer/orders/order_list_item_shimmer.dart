import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderListItemShimmer extends StatelessWidget {
  const OrderListItemShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.shadowDecoration(
        AppStyle.whiteColor,
        AppStyle.greyColor.withOpacity(0.04),
        6,
      ),
      padding: EdgeInsets.symmetric(horizontal: 15,vertical: 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonWidget(
                      width: 75,
                      height: 12,
                      radius: 0,
                    ),
                    const SizedBox(height: 10),
                    SkeletonWidget(
                      width: 150,
                      height: 10,
                      radius: 0,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SkeletonWidget(
                      width: 85,
                      height: 12,
                      radius: 0,
                    ),
                    const SizedBox(height: 10),
                    SkeletonWidget(
                      width: 120,
                      height: 10,
                      radius: 0,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20,),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonWidget(
                      width: 50,
                      height: 12,
                      radius: 0,
                    ),
                    const SizedBox(height: 10),
                    SkeletonWidget(
                      width: 25,
                      height: 10,
                      radius: 0,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                    SkeletonWidget(
                      width: 75,
                      height: 12,
                      radius: 0,
                    ),
                    const SizedBox(height: 10),
                    SkeletonWidget(
                      width: 80,
                      height: 10,
                      radius: 0,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SkeletonWidget(
                      width: 80,
                      height: 12,
                      radius: 0,
                    ),
                    const SizedBox(height: 10),
                    SkeletonWidget(
                      width: 60,
                      height: 10,
                      radius: 0,
                    ),
                  ],
                ),
              ),

            ],
          ),
        ],
      ),
    );
  }
}
