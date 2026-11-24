import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/features/nav_bar_pages/brand/models/brand_model.dart';
import 'package:rana/features/products/products_list_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BrandGridItemWidget extends StatelessWidget {
  final double imageWidth;
  final double imageHeight;
  final BrandModel brandModel;
  const BrandGridItemWidget({required this.imageWidth,required this.imageHeight,required this.brandModel});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: ()=> Get.to(ProductsListPage(
        id: brandModel.id.toString(),
        type: 'brand',
        ), arguments: [{'type':'brand','id':brandModel.id.toString()}],
      ),
      child: Container(
        width: imageWidth+60,
        height: imageHeight+50,
        decoration: AppDecorations.borderedDecoration(0,AppStyle.secondaryColor,Colors.transparent,borderWidth: 0.5),
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CachedImageWidget(
              width: imageWidth,
              height: imageHeight,
              imageUrl: brandModel.logo,
            ),
            Text(brandModel.name),
          ],
        ),
      ),
    );
  }
}
