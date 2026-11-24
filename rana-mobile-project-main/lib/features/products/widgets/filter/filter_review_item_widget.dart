import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/products/controllers/products_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterReviewItemWidget extends StatelessWidget {
  final bool isSelected;
  final int rate;
  final String? id;
  const FilterReviewItemWidget({required this.isSelected,required this.rate,required this.id});

  @override
  Widget build(BuildContext context) {
    productsController controller = Get.find(tag: id!=null?id:null);
    return InkWell(
      onTap: ()=> controller.onReviewSelected(rate),
      child: Container(
        height: 50,
        decoration: AppDecorations.borderedDecoration(0, isSelected?AppStyle.primaryColor:AppStyle.dividerColor.withOpacity(0.7), AppStyle.whiteColor),
        padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
        child: ListView.separated(
            itemCount: rate,
            scrollDirection: Axis.horizontal,
            itemBuilder: (context,index){
              return Icon(Icons.star,color: AppStyle.goldColor,);
            },
            separatorBuilder: (context,index){
              return const SizedBox(width: 4,);
            }
        ),
      ),
    );
  }
}
