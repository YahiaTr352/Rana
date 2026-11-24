import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:flutter/material.dart';

class NotificationShimmer extends StatelessWidget {
  const NotificationShimmer();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: AppStyle.notificationBackgroundColor,
          radius: 25,
          child: Assets.icons.notificatiionDrawer.svg(width: 16,height: 19),
        ),
        const SizedBox(width: 10,),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5,),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonWidget(
                    width: 150,
                    height: 10,
                    radius: 0,
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: SkeletonWidget(
                      width: 10,
                      height: 10,
                      isCircular: true,
                    ),
                  )
                ],
              ),
              const SizedBox(height: 5,),
              SkeletonWidget(
                height: 10,
                radius: 0,
              ),
              const SizedBox(height: 15,),
              SkeletonWidget(
                width: 75,
                height: 10,
                radius: 0,
              ),
              const SizedBox(height: 10,),
              Divider(height: 30,color: AppStyle.dividerColor.withOpacity(0.5),)
            ],
          ),
        )
      ],
    );
  }
}
