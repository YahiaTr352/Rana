
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';

class ReviewShimmer extends StatelessWidget {
  const ReviewShimmer();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonWidget(
          width: 50,
          height: 50,
          isCircular: true,
        ),
        const SizedBox(width: 10,),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonWidget(
                width: 80,
                height: 15,
                radius: 0,
              ),
              const SizedBox(height: 8,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SkeletonWidget(
                    width: 70,
                    height: 10,
                    radius: 0,
                  ),
                  SkeletonWidget(
                    width: 90,
                    height: 10,
                    radius: 0,
                  ),
                ],
              ),
              const SizedBox(height: 8,),
              SkeletonWidget(
                height: 10,
                radius: 0,
              ),
              const SizedBox(height: 4,),
              SkeletonWidget(
                height: 10,
                radius: 0,
              ),
              const SizedBox(height: 4,),
              SkeletonWidget(
                height: 10,
                radius: 0,
              ),
              const SizedBox(height: 4,),
              SkeletonWidget(
                height: 10,
                radius: 0,
              ),
              const SizedBox(height: 4,),
              SkeletonWidget(
                height: 10,
                radius: 0,
              ),
            ],
          ),
        )
      ],
    );
  }
}
