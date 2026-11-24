import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/price_discount_widget.dart';
import 'package:flutter/material.dart';
import 'package:rana/features/nav_bar_pages/home/models/product_model.dart';
import 'package:rana/features/product_detail/product_details_page.dart';

class ProductListItemWidget extends StatelessWidget {
  final ProductModel productModel;
  const ProductListItemWidget({required this.productModel});

  @override
  Widget build(BuildContext context) {
    AppController controller =Get.find();
    return InkWell(
      onTap: ()=> Get.to(ProductDetailsPage(tag: productModel.id.toString()),
          arguments: {'endPoint':productModel.id.toString()},preventDuplicates: false),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CachedImageWidget(
              imageUrl: productModel.thumbnailImage,
              width: 100,
              height: Get.height*0.15,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 10,),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      productModel.category,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppStyle.lightGreyTextColor
                      ),
                    ),
                    const SizedBox(height: 5,),
                    Text(
                      productModel.name,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: AppStyle.blackTextColor,
                        fontWeight: AppFontWeight.medium,
                        height: 1.8,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5,),
                    PriceDiscountWidget(
                      price: controller.getPriceAfterCurrency(productModel.mainPrice),
                      discount: controller.getPriceAfterCurrency(productModel.strokedPrice),
                      isBold: true,
                      hasDiscount: productModel.hasDiscount,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
