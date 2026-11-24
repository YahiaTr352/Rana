import 'package:flutter/material.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/app_grid_view.dart';
import 'package:rana/features/nav_bar_pages/home/shimmer/product_shimmer.dart';

class ProductsGridShimmer extends StatelessWidget {
  const ProductsGridShimmer();

  @override
  Widget build(BuildContext context) {
    return AppGridView(
      itemsCount: 10,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      itemBuilder: (BuildContext context, int index) {
        return ItemAnimation(
          index: index,
          elementCount: 10,
          child: ProductShimmer(),
        );
      },
    );
  }
}
