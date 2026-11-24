
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/features/product_detail/shimmer/product_detail/product_list_item_shimmer.dart';

class ReturnedOrderDetailShimmer extends StatelessWidget {
  const ReturnedOrderDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimationLimiter(
            child: ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              shrinkWrap: true,
              padding: EdgeInsets.only(bottom: 10),
              clipBehavior: Clip.none,
              itemBuilder: (context,index){
                return ItemAnimation(
                  index: index,
                  elementCount: 3,
                  child: ProductListItemShimmer(),
                );
              },
              separatorBuilder: (context,index){
                return const SizedBox(height: 15,);
              },
            ),
        ),
        const SizedBox(height: 10,),
      ],
    );
  }
}
