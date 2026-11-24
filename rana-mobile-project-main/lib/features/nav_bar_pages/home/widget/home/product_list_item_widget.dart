import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:rana/features/product_detail/product_details_page.dart';

class ProductListItemWidget extends StatelessWidget {
  final String productName;
  final int productId;
  final String imageUrl;
  const ProductListItemWidget({required this.productName,required this.imageUrl,required this.productId});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: ()=> Get.to(ProductDetailsPage(tag: productId.toString()),arguments: {'endPoint':productId.toString()}),
      child: SizedBox(
        width: 115,
        height: 165,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            CachedImageWidget(
              imageUrl: imageUrl,
              width: 115,
              height: 165,
              fit: BoxFit.fill,
            ),
            Container(
              color: Colors.black38,
              margin: EdgeInsets.only(top: 130),
              padding: EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              child: Text(
                productName,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(color: AppStyle.whiteColor,fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )
          ],
        ),
      ),
    );
  }
}


