import 'package:rana/core/routes.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/app_grid_view.dart';
import 'package:rana/features/nav_bar_pages/home/controllers/home_controller.dart';
import 'package:rana/features/nav_bar_pages/home/shimmer/product_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/products/products_list_page.dart';
import 'product_grid_item_widget.dart';
import 'see_more_widget.dart';

class ProductSectionWidget extends StatelessWidget {
  final bool isLoading;
  const ProductSectionWidget({required this.isLoading});

  @override
  Widget build(BuildContext context) {
    HomePageController controller = Get.find();
    return Column(
      children: [
        SeeMoreWidget(
          title: 'Latest products'.tr,
            onTap: ()=> Get.to(ProductsListPage(
              id: null,
              type: 'all',
            ),arguments: [{'type': 'all'}],preventDuplicates: false)
        ),
        const SizedBox(height: 8,),
        AppGridView(
          itemsCount: controller.productsLoading?6:controller.products.length,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          itemBuilder: (BuildContext context, int index) {
            return ItemAnimation(
              index: index,
              elementCount: controller.productsLoading?6:controller.products.length,
              child: isLoading? const ProductShimmer(): ProductGridItemWidget(product: controller.products[index]),
            );
          },
        ),
      ],
    );
  }
}
