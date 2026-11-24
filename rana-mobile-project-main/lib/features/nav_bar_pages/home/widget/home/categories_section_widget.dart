import 'package:rana/core/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/nav_bar_pages/home/controllers/home_controller.dart';
import 'package:rana/features/nav_bar_pages/home/shimmer/home_category_shimmer.dart';
import 'category_list_item_widget.dart';
import 'see_more_widget.dart';

class CategoriesSectionWidget extends StatelessWidget {
  final bool isLoading;
  const CategoriesSectionWidget({required this.isLoading});

  @override
  Widget build(BuildContext context) {
    HomePageController controller = Get.find();
    return Column(
      children: [
        SeeMoreWidget(
          title: 'categories'.tr,
          onTap: ()=> Nav.to(Pages.categories),
        ),
        const SizedBox(height: 8,),
        SizedBox(
          height: 100,
          child: ListView.separated(
            itemCount: controller.categoryLoading?6:controller.categoryLoading?6:controller.categories.length>4?4:controller.categories.length,
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsetsDirectional.symmetric(horizontal: 10),
            itemBuilder: (context,index){
              return isLoading?
              HomeCategoryShimmer():
              CategoryListItemWidget(categoryModel: controller.categories[index]);
            },
            separatorBuilder: (context,index){
              return const SizedBox(width: 17,);
            },
          ),
        ),
      ],
    );
  }
}
