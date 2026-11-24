import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/utils/share.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/image_zoom.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:rana/features/nav_bar_pages/home/widget/home/see_more_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/shimmer/product_detail/product_detail_shimmer.dart';
import 'package:rana/features/product_detail/widgets/product_detail_widgets/product_colors_and_sizes_widget.dart';
import 'package:rana/features/product_detail/widgets/product_detail_widgets/product_description_widget.dart';
import 'package:rana/features/products/products_list_page.dart';
import 'controllers/product_controller.dart';
import 'reviews_page.dart';
import 'shimmer/product_detail/product_list_item_shimmer.dart';
import 'widgets/product_detail_widgets/more_detail_widget.dart';
import 'widgets/product_detail_widgets/product_detail_bottom_sheet.dart';
import 'widgets/product_detail_widgets/product_list_item_widget.dart';
import 'widgets/product_detail_widgets/product_main_detail_widget.dart';
import 'widgets/product_detail_widgets/product_name_and_rating_section_widget.dart';

class ProductDetailsPage extends StatelessWidget {
  final String tag;
  final bool? withoutBackButton;
  ProductDetailsPage({required this.tag,this.withoutBackButton});

  late ProductController controller = Get.put(ProductController(), tag: tag);


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomSheet: ProductDetailBottomSheet(tag: tag,),
      body: SingleChildScrollView(
        child: Obx(
            (){
              if (controller.detailsLoading||controller.relatedProductLoading) {
                return ProductDetailShimmer(withoutBackButton: withoutBackButton,);
              }else{
                return Column(
                  children: [
                    AppBarNavBar(
                      centerWidget: Expanded(
                        child: Text(
                          controller.detail.name,
                          style: Theme.of(context).textTheme.titleLarge!.copyWith(
                              color: AppStyle.blackTextColor,
                              fontWeight: AppFontWeight.medium
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      withTopPadding: true,
                      trailingIcon: const Icon(
                        Icons.share,
                        color: AppStyle.blackTextColor
                      ),
                      leadingIcon: withoutBackButton!=null&&withoutBackButton==true?SizedBox(width: 20,height: 20,):Icon(Icons.arrow_back,color: AppStyle.blackTextColor,),
                      trailingOnTap: ()async=>
                      await ShareHelper.shareProductLink(controller.detail.slug),
                      leadingOnTap:  withoutBackButton!=null&&withoutBackButton==true?null:() => Get.back(),
                    ),
                    Obx(
                        ()=> InkWell(
                          onTap: ()=> ImageZoom().zoom(controller.productPhotos[controller.selectedImage.value].path,controller.productPhotos.map((e) => e.path).toList()),
                          child: CachedImageWidget(
                              imageUrl: controller.productPhotos[controller.selectedImage.value].path,
                              width: Get.width,
                              fit: BoxFit.cover,
                              loadingHeight: 500,
                          ),
                        ),
                    ),

                    SizedBox(
                      height: 95,
                      child: Obx(
                          ()=> ListView.separated(
                            itemCount: controller.productPhotos.length,
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
                            itemBuilder: (context,index){
                              return Obx(
                                ()=> InkWell(
                                  onTap: (){
                                    controller.selectedImage.value= index;
                                  },
                                  child: Container(
                                    decoration: AppDecorations.borderedDecoration(0, controller.selectedImage.value==index?AppStyle.primaryColor:Colors.transparent, Colors.transparent,borderWidth: 2),
                                    child: CachedImageWidget(
                                      imageUrl: controller.productPhotos[index].path,
                                      width: 50,
                                      height: 70,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                )
                              );
                            },
                            separatorBuilder: (context,index){
                              return SizedBox(width: 10,);
                            },
                          ),
                      )
                    ),
                    const SizedBox(height: 10,),
                    ProductNameAndRatingSectionWidget(tag: tag,),
                    const SizedBox(height: 10,),
                    ProductDescriptionWidget(
                      description: controller.detail.description,
                    ),
                    const SizedBox(height: 10,),
                    ProductColorsAndSizesWidget(tag: tag),
                    const SizedBox(height: 10,),
                    ProductMainDetailWidget(tag: tag,),
                    const SizedBox(height: 10,),
                    MoreDetailWidget(
                      title: 'Product Rating'.tr,
                      onTap: (){Get.to(ReviewsPage(),arguments: {'id': controller.detail.id});},
                    ),
                    const SizedBox(height: 10,),
                    SeeMoreWidget(
                      title: 'new arrive'.tr,
                      onTap: () =>
                          Get.to(ProductsListPage(
                            id: controller.detail.id.toString(),
                            type: 'related_product',
                          ), arguments: [{'type': 'related_product', 'id': controller.detail.id.toString()}],
                       ),
                    ),
                    ListView.separated(
                      itemCount: controller.products.length > 5 ? 5 : controller.products.length,
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return ProductListItemWidget(
                          productModel: controller.products[index],
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const SizedBox(height: 10,);
                      },
                    ),
                    const SizedBox(height: 120,),
                  ],
                );
              }
            }
        )
      ),
    );
  }
}
