import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';

class FlashDealShimmer extends StatelessWidget {
  const FlashDealShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SkeletonWidget(
          height: 115,
          radius: 10,
        ),
        const SizedBox(height: 10,),
        SkeletonWidget(
          height: 10,
          width: 120,
          radius: 0,
        ),

        const SizedBox(height: 10,),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                SkeletonWidget(
                  height: 20,
                  width: 50,
                  radius: 0,
                ),
                const SizedBox(height: 8,),
                SkeletonWidget(
                  height: 10,
                  width: 20,
                  radius: 0,
                ),
              ],
            ),
            const SizedBox(width: 15,),
            Column(
              children: [
                SkeletonWidget(
                  height: 20,
                  width: 50,
                  radius: 0,
                ),
                const SizedBox(height: 8,),
                SkeletonWidget(
                  height: 10,
                  width: 20,
                  radius: 0,
                ),
              ],
            ),
            const SizedBox(width: 15,),
            Column(
              children: [
                SkeletonWidget(
                  height: 20,
                  width: 50,
                  radius: 0,
                ),
                const SizedBox(height: 8,),
                SkeletonWidget(
                  height: 10,
                  width: 20,
                  radius: 0,
                ),
              ],
            ),
            const SizedBox(width: 15,),
            Column(
              children: [
                SkeletonWidget(
                  height: 20,
                  width: 50,
                  radius: 0,
                ),
                const SizedBox(height: 8,),
                SkeletonWidget(
                  height: 10,
                  width: 20,
                  radius: 0,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
