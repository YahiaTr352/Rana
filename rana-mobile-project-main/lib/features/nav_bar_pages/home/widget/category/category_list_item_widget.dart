import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:rana/features/nav_bar_pages/home/models/category_model.dart';
import 'package:rana/features/products/products_list_page.dart';

class CategoryListItemWidget extends StatelessWidget {
  final CategoryModel categoryModel;
  const CategoryListItemWidget({required this.categoryModel});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){
        Get.to(ProductsListPage(
          id: categoryModel.id.toString(),
          type: 'category',
        ),arguments: [{'type':'category','id':categoryModel.id.toString()}],preventDuplicates: false);
      },
      child: Column(
        children: [
          CachedImageWidget(
            imageUrl: categoryModel.banner,
            width: 100,
            height: 100
          ),
          const SizedBox(height: 4,),
          Text(
            categoryModel.name,
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: AppFontWeight.regular),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
