import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';
import 'package:rana/core/style/style.dart';

class BrandShimmer extends StatelessWidget {
  final double imageWidth;
  final double imageHeight;
  const BrandShimmer({required this.imageWidth,required this.imageHeight});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: imageWidth+60,
      height: imageHeight+50,
      decoration: AppDecorations.borderedDecoration(0,AppStyle.secondaryColor,Colors.transparent,borderWidth: 0.5),
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          SkeletonWidget(width: imageWidth,height: imageHeight,radius: 0,),
          SkeletonWidget(width: 70,height: 8,radius: 0,),
        ],
      ),
    );
  }
}
