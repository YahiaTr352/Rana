import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/app_grid_view.dart';
import 'package:rana/core/widgets/error_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'brands_controller.dart';
import 'shimmer/brand_shimmer.dart';
import 'widgets/brand_grid_item_widget.dart';

class BrandsPage extends StatelessWidget {
  const BrandsPage();
  @override
  Widget build(BuildContext context) {
    BrandsController controller = Get.put(BrandsController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'Brands'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium
              ),
            ),
            withTopPadding: true,
            trailingIcon: SizedBox(width: 35,height: 35,),
            leadingIcon: Icon(Icons.arrow_back,color: AppStyle.blackTextColor,),
            trailingOnTap: () {},
            leadingOnTap: () => Get.back(),
          ),
          const SizedBox(height: 10,),
          Expanded(
            child: Obx(
                ()=> !controller.brandsLoading&&controller.hasBrandsError?
                AppErrorWidget(
                  error: controller.brandsError,
                  onTap: ()async => controller.loadBrandsData(),
                ):
                !controller.brandsLoading&&controller.brands.isEmpty?
                AppErrorWidget(
                  error: 'No Brands Found Until Now'.tr,
                  onTap: ()async => controller.loadBrandsData(),
                ):
                SingleChildScrollView(
                  child: AppGridView(
                    itemsCount: controller.brandsLoading?10:controller.brands.length,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemBuilder: (BuildContext context, int index) {
                      return ItemAnimation(
                        index: index,
                        elementCount: controller.brandsLoading?10:controller.brands.length,
                        child: controller.brandsLoading? BrandShimmer(imageWidth: 120,imageHeight: 120,):BrandGridItemWidget(imageWidth: 120,imageHeight: 120,brandModel: controller.brands[index]),
                      );
                    },
                  ),
                )
            ),
          )
        ],
      ),
    );
  }
}
