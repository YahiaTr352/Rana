import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';

class AddressItemShimmer extends StatelessWidget {
  const AddressItemShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.borderedDecoration(0,AppStyle.secondaryColor,Colors.transparent,borderWidth: 0.5),
      padding: EdgeInsets.symmetric(horizontal: 18,vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonWidget(width: 60,height: 10,radius: 0,),
              const SizedBox(width: 20,),
              SkeletonWidget(width: 150,height: 10,radius: 0,),
            ],
          ),
          const SizedBox(height: 12,),
          Row(
            children: [
              SkeletonWidget(width: 60,height: 10,radius: 0,),
              const SizedBox(width: 20,),
              SkeletonWidget(width: 100,height: 10,radius: 0,),
            ],
          ),
          const SizedBox(height: 12,),
          Row(
            children: [
              SkeletonWidget(width: 50,height: 10,radius: 0,),
              const SizedBox(width: 20,),
              SkeletonWidget(width: 100,height: 10,radius: 0,),
            ],
          ),
          const SizedBox(height: 12,),
          Row(
            children: [
              SkeletonWidget(width: 85,height: 10,radius: 0,),
              const SizedBox(width: 20,),
              SkeletonWidget(width: 150,height: 10,radius: 0,),
            ],
          ),
          const SizedBox(height: 4,),
        ],
      ),
    );
  }
}
