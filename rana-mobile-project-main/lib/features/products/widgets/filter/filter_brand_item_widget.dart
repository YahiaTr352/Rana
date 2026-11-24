import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/features/nav_bar_pages/brand/models/brand_model.dart';
import 'package:rana/features/products/controllers/products_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterBrandItemWidget extends StatelessWidget {
  final bool isSelected;
  final BrandModel brand;
  final String? id;
  const FilterBrandItemWidget({required this.isSelected,required this.brand,required this.id});

  @override
  Widget build(BuildContext context) {
    productsController controller = Get.find(tag: id!=null?id:null);
    return InkWell(
      onTap: ()=> controller.onBrandSelected(brand.id),
      child: Container(
        height: 40,
        decoration: AppDecorations.borderedDecoration(0, isSelected?AppStyle.primaryColor:AppStyle.dividerColor, AppStyle.whiteColor),
        padding: EdgeInsets.symmetric(horizontal: 8,vertical: 6),
        child: CachedImageWidget(
          imageUrl: brand.logo,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
