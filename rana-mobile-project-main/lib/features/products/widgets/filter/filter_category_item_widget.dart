import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/nav_bar_pages/home/models/category_model.dart';
import 'package:rana/features/products/controllers/products_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterCategoryItemWidget extends StatelessWidget {
  final bool isSelected;
  final CategoryModel category;
  const FilterCategoryItemWidget({required this.isSelected,required this.category});

  @override
  Widget build(BuildContext context) {
    productsController controller = Get.find();
    return InkWell(
      onTap: ()=> controller.onCategorySelected(category.id),
      child: Container(
        decoration: AppDecorations.borderedDecoration(0, isSelected?AppStyle.primaryColor:AppStyle.dividerColor.withOpacity(0.7), AppStyle.whiteColor),
        padding: EdgeInsets.symmetric(horizontal: 20,vertical: 10),
        margin: EdgeInsets.symmetric(vertical: 5,horizontal: 5),
        child: Text(
          category.name,
          style: Theme.of(context).textTheme.titleSmall!.copyWith(color: isSelected?AppStyle.primaryColor:AppStyle.greyTextColor),
        ),
      ),
    );
  }
}
