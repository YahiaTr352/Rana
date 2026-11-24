import 'package:rana/core/constants/enum.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/app_grid_view.dart';
import 'package:rana/core/widgets/app_text_feild.dart';
import 'package:rana/core/widgets/error_widget.dart';
import 'package:rana/core/widgets/pager/grid_view_pager.dart';
import 'package:rana/features/nav_bar_pages/home/shimmer/product_shimmer.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:rana/features/nav_bar_pages/home/widget/products_page_widgets/product_option_list_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/products/controllers/products_controller.dart';
import 'package:rana/features/products/widgets/products/sub_category_list_widget.dart';
import '../nav_bar_pages/home/widget/home/product_grid_item_widget.dart';

class ProductsListPage extends StatelessWidget {
  final String? id;
  final String type;
  ProductsListPage({required this.id,required this.type});

  late productsController controller = Get.put(productsController(),tag: type=='category'?id:null);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Expanded(
              child: AppTextField(
                controller.searchController,
                hint: 'Search product'.tr,
                type: FieldTypeEnum.BorderLess,
                onFieldSubmitted: (input) {
                  controller.searchProduct();
                },
              ),
            ),
            withTopPadding: true,
            trailingIcon: Row(
              children: [
                InkWell(
                  onTap: ()=> controller.clearSearchField(),
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: Icon(Icons.highlight_remove),
                  ),
                ),

                InkWell(
                  onTap: ()=> controller.searchProduct(),
                  child: Padding(
                    padding: EdgeInsets.all(5),
                    child: Assets.icons.searchIcon.svg(),
                  ),
                ),
              ],
            ),
            leadingIcon: Icon(
              Icons.arrow_back,
              color: AppStyle.blackTextColor,
            ),
            trailingOnTap: () {},
            leadingOnTap: () => Get.back(),
          ),
          ProductOptionListWidget(id: controller.categoryId),
          const SizedBox(
            height: 10,
          ),
          Obx(
              ()=> SubCategoryListWidget(
                isLoading: controller.subCategoryLoading,
                categories: controller.subCategory.value,
                onTap: (index){
                  controller.onSubCategorySelected(controller.subCategory[index]);
                },
                selectedCategory: controller.selectedSubCategory.value,
              )
          ),
          const SizedBox(
            height: 10,
          ),
          Expanded(
            child: Obx(() {
              if(controller.productsLoading&&controller.products.isEmpty){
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
              }else if(!controller.productsLoading&&controller.hasProductsError){
                return AppErrorWidget(
                  error: controller.productsError,
                  onTap: ()async=> controller.initialPage(),
                );
              }else if(!controller.productsLoading&&controller.products.isEmpty){
                return AppErrorWidget(
                  error: 'No Products Found'.tr,
                  onTap: ()async=> controller.loadProductsData(),
                );
              }else if(!controller.productsLoading&&controller.products.isNotEmpty){
                return GridViewPager(
                  pageDataLimit: 12,
                  scrollController: controller.scrollController,
                  data: controller.products,
                  onRefresh: ()=> controller.loadProductsData(),
                  onEndOfPage: ()=> controller.loadProductsDataAgain(),
                  shimmerWidget: ProductShimmer(),
                  buildWidget: (index){
                    return ProductGridItemWidget(product: controller.products[index]);
                  },
                  page: controller.page,
                );
              }else{
                return const SizedBox();
              }
            }),
          ),
        ],
      ),
    );
  }
}
