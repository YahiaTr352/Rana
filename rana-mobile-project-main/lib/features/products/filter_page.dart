import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/app_grid_view.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/products/controllers/products_controller.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/products/widgets/filter/filter_bottom_sheet_widget.dart';
import 'package:rana/features/products/widgets/filter/filter_title_widget.dart';

import 'widgets/filter/filter_brand_item_widget.dart';
import 'widgets/filter/filter_category_item_widget.dart';
import 'widgets/filter/filter_price_section_widget.dart';
import 'widgets/filter/filter_review_item_widget.dart';


class FilterPage extends StatelessWidget {
  late String? id;
  FilterPage({required this.id});

  @override
  Widget build(BuildContext context) {
    late productsController controller = Get.find(tag: id!=null?id:null);
    return Scaffold(
      bottomSheet: FilterBottomSheetWidget(id: id),
      body: SingleChildScrollView(
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppBarNavBar(
                centerWidget: Text(
                  'filters'.tr,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: AppStyle.primaryColor,
                      fontWeight: AppFontWeight.medium
                  ),
                ),
                trailingIcon: const SizedBox(height: 35,width: 35,),
                leadingIcon: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close),
                ),
                trailingOnTap: () {},
                leadingOnTap: () {Get.back();},
              ),
              Visibility(
                visible: controller.type!='brand',
                child: FilterTitleWidget(title: 'Brands'.tr),
              ),
              Visibility(
                visible: controller.type!='brand',
                child: Obx(
                        ()=> AppGridView(
                          itemsCount: controller.brandsLoading?6:controller.brands.length,
                          crossAxisCount: 4,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          padding: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
                          itemBuilder: (context,index){
                            return Obx(
                               ()=> controller.brandsLoading?
                               SkeletonWidget(height: 40,):
                               ItemAnimation(
                                   index: index,
                                   elementCount: controller.brands.length,
                                   child: FilterBrandItemWidget(isSelected: controller.isBrandSelected(controller.brands[index].id),brand: controller.brands[index],id: id,))
                            );
                          },
                    )
                ),
              ),
              Visibility(
                visible: controller.type!='category',
                child: FilterTitleWidget(title: 'categories'.tr),
              ),
              Visibility(
                visible: controller.type!='category',
                child: Obx(
                    ()=> controller.categoryLoading? AppGridView(
                      itemsCount: 6,
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      padding: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
                      itemBuilder: (context,index){
                        return SkeletonWidget(height: 40,);
                      },
                    ):Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: AnimationLimiter(
                        child: Wrap(
                          children: <Widget>[
                            for(int index=0;index< controller.categories.length;index++)
                              ItemAnimation(
                                  index: index,
                                  elementCount: controller.categories.length,
                                  child: FilterCategoryItemWidget(isSelected: controller.isCategorySelected(controller.categories[index].id),category: controller.categories[index],)),
                          ],
                        ),
                      ),
                    )
                ),
              ),
              FilterTitleWidget(title: 'price range'.tr),
              FilterPriceSectionWidget(id: id),
              Obx(
                () => Visibility(
                  visible: controller.priceError.isNotEmpty,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Padding(
                      padding: EdgeInsets.only(top: 10,bottom: 20,right: 15,left: 15),
                      child: Text(controller.priceError,style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.redColor),),
                    ),
                  ),
                ),
              ),
              FilterTitleWidget(title: 'reviews'.tr),
              AppGridView(
                itemsCount: 5,
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                padding: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
                itemBuilder: (context,index){
                  return Obx(
                     ()=> FilterReviewItemWidget(isSelected: controller.isReviewSelected(index+1),rate: index+1,id: id,)
                  );
                },
              ),
              const SizedBox(height: 80,),
            ],
          ),
        ),
      ),
    );
  }
}
