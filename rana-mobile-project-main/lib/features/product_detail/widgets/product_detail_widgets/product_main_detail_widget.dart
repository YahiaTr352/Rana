import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/widgets/price_discount_widget.dart';
import 'package:rana/features/product_detail/controllers/product_controller.dart';
import 'package:rana/features/products/products_list_page.dart';
import 'detail_item_widget.dart';
import 'product_counter_widget.dart';
import 'underline_cell_widget.dart';

class ProductMainDetailWidget extends StatelessWidget {
  final String tag;
  const ProductMainDetailWidget({required this.tag});

  @override
  Widget build(BuildContext context) {
    ProductController controller =Get.find(tag: tag);
    return Container(
      decoration: AppDecorations.shadowDecoration(AppStyle.whiteColor, AppStyle.dividerColor.withOpacity(0.15), 13),
      padding: EdgeInsets.symmetric(horizontal: 15,vertical: 15),
      margin: EdgeInsets.symmetric(horizontal: 15,vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Price:'.tr,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.blackTextColor,fontWeight: AppFontWeight.bold),
              ),
              const SizedBox(width: 6,),
              Obx(
                  ()=> PriceDiscountWidget(
                    price: controller.appController.getPriceAfterCurrency(controller.optionPrice),
                    discount: controller.appController.getPriceAfterCurrency(controller.detail.strokedPrice),
                    hasDiscount: controller.detail.hasDiscount,
                  ),
              ),
            ],
          ),
          const SizedBox(height: 12,),
          Divider(
            color: AppStyle.dividerColor.withOpacity(0.5),
            height: controller.optionSku.isEmpty?0:null,
          ),
          const SizedBox(height: 5,),
          DetailItemWidget(
            firstText: 'SKU:'.tr,
            secondText: controller.optionSku,
            isVisible: controller.optionSku.isNotEmpty,
          ),
          SizedBox(height: controller.optionSku.isNotEmpty?15:5,),
          UnderlineCellWidget(
            title: 'Brands:'.tr,
            value: controller.detail.brand.name,
            isVisible: controller.detail.brand.name.isNotEmpty,
            onTap: (){
              Get.to(ProductsListPage(
                id: controller.detail.brand.id.toString(),
                type: 'brand',
              ), arguments: [{'type':'brand','id':controller.detail.brand.id.toString()}],
              );
              // Nav.to(Pages.products,arguments: [{'type':'brand','id':controller.detail.brand.id.toString()}]);
            },
          ),
          const SizedBox(height: 15,),
          UnderlineCellWidget(
            title: 'Category:'.tr,
            value: controller.detail.category,
            isVisible: controller.detail.category.isNotEmpty,
            onTap: (){
              Get.to(
                ProductsListPage(
                  id: controller.detail.categoryId.toString(),
                  type: 'category',
                ), arguments: [{'type':'category','id':controller.detail.categoryId.toString()}],
              );
              // Nav.to(Pages.products,arguments: [{'type':'category','id':controller.detail.categoryId.toString()}]);
            },
          ),
          const SizedBox(height: 10,),
          Divider(
            color: AppStyle.dividerColor.withOpacity(0.5),
          ),
          const SizedBox(height: 10,),
          Row(
            children: [
              Text(
                'Quantity:'.tr,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.secondaryColor),
              ),
              const SizedBox(width: 12,),
              ProductCounterWidget(price: controller.optionPrice,tag: tag,),
            ],
          ),
          const SizedBox(height: 15,),
          Row(
            children: [
              Text(
                'Total Price:'.tr,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.secondaryColor),
              ),
              const SizedBox(width: 6,),
              Obx(
                  ()=> Text(
                    controller.appController.getPriceAfterCurrency(controller.totalPrice),
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.primaryColor,fontWeight: AppFontWeight.medium),
                  )
              ),
            ],
          ),

        ],
      ),
    );
  }
}
