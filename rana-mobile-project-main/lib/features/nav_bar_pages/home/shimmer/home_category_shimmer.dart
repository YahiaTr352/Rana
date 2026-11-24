import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';

class HomeCategoryShimmer extends StatelessWidget {
  const HomeCategoryShimmer();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SkeletonWidget(
          width: 68,
          height: 68,
          radius: 0,
        ),
        const SizedBox(height: 12,),
        SkeletonWidget(
          width: 50,
          height: 10,
          radius: 0,
        ),
      ],
    );
  }
}
