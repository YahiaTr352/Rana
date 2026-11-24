import 'package:get/get.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';

class ProductShimmer extends StatelessWidget {
  const ProductShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
            child: SkeletonWidget(
              width: double.infinity,
              height: Get.height*0.27,
              radius: 0,
            )
        ),
        const SizedBox(height: 8,),
        SkeletonWidget(width: 100,height: 10,radius: 0,),
        const SizedBox(height: 4,),
        SkeletonWidget(height: 10,radius: 0,),
        const SizedBox(height: 4,),
        SkeletonWidget(height: 10,radius: 0,),
        const SizedBox(height: 4,),
        SkeletonWidget(width:50,height: 10,radius: 0,)
      ],
    );
  }

}
