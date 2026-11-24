import 'package:flutter/material.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';

class CategoryGridItemShimmer extends StatelessWidget {
  CategoryGridItemShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SkeletonWidget(
          radius: 0,
          width: 100,
          height: 100
        ),
        const SizedBox(height: 12,),
        SkeletonWidget(
          width: 90,
          height: 15,
          radius: 0,
        ),
        const SizedBox(height: 10,),
        SkeletonWidget(
          width: 60,
          height: 12,
          radius: 0,
        ),
      ],
    );
  }
}
