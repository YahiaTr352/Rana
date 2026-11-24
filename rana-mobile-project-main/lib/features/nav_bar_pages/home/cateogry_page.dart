import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/app_grid_view.dart';
import 'package:rana/core/widgets/error_widget.dart';
import 'package:rana/features/nav_bar_pages/home/controllers/category_controller.dart';
import 'package:rana/features/nav_bar_pages/home/widget/category/category_list_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'shimmer/category_grid_item_shimmer.dart';
import 'widget/app_bar_nav_bar.dart';

class CategoryPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    CategoryController controller = Get.put(CategoryController());
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'categories'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: AppStyle.blackTextColor,
                fontWeight: AppFontWeight.medium
              ),
            ),
            trailingIcon: SizedBox(width: 35,height: 35,),
            leadingIcon: Icon(Icons.arrow_back),
            trailingOnTap: () {},
            leadingOnTap: () {Get.back();},
          ),
          const SizedBox(
            height: 10,
          ),
          Expanded(
            child: Obx(
                (){
                  if(!controller.categoryLoading&&controller.categories.isEmpty){
                    return AppErrorWidget(
                      error: 'No Categories Found Until Now'.tr,
                      onTap: ()=> controller.loadCategoryData(),
                    );
                  }else{
                    return AppGridView(
                      itemsCount: controller.categoryLoading?15:controller.categories.length,
                      crossAxisCount: 3,
                      crossAxisSpacing: 5,
                      mainAxisSpacing: 5,
                      padding: EdgeInsets.only(left: 16,right: 16,bottom: 10,top: 10),
                      itemBuilder: (context,index){
                        return ItemAnimation(
                          index: index,
                          elementCount: controller.categoryLoading?15:controller.categories.length,
                          child: controller.categoryLoading?CategoryGridItemShimmer():CategoryListItemWidget(categoryModel: controller.categories[index]),
                        );
                      },
                    );
                  }
                },
            ),
          ),
        ],
      ),
    );
  }
}
