import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/price_discount_widget.dart';
import 'package:flutter/material.dart';
import 'package:rana/features/nav_bar_pages/home/models/product_model.dart';
import 'package:rana/features/product_detail/product_details_page.dart';

class ProductGridItemWidget extends StatelessWidget {
  final ProductModel product;
  const ProductGridItemWidget({required this.product});

  @override
  Widget build(BuildContext context) {
    AppController controller =Get.find();
    return InkWell(
      onTap: ()=> Get.to(ProductDetailsPage(tag: product.id.toString()),arguments: {'endPoint':product.id.toString()}),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CachedImageWidget(
            imageUrl: product.thumbnailImage,
            width: double.infinity,
            height: Get.height*0.27,
            radius: 0,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 8,),
          Text(
            product.category,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(color: AppStyle.primaryColor),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4,),
          Text(
            product.name,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: AppStyle.boldGreyTextColor,
              fontWeight: FontWeight.bold
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4,),
          PriceDiscountWidget(
            price: controller.getPriceAfterCurrency(product.mainPrice),
            discount: controller.getPriceAfterCurrency(product.strokedPrice),
            hasDiscount: product.hasDiscount,
          )
        ],
      ),
    );
  }
}
