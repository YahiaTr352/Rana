import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/controllers/product_controller.dart';

class ProductCounterWidget extends StatelessWidget {
  final num price;
  final String tag;
  const ProductCounterWidget({required this.price,required this.tag});

  @override
  Widget build(BuildContext context) {
    ProductController controller =Get.find(tag: tag);
    return  Container(
      // decoration: AppDecorations.borderedDecoration(0, AppStyle.dividerColor.withOpacity(0.5), AppStyle.whiteColor),
      width: 150,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          InkWell(
            onTap: (){
              controller.decrement(price);
            },
            child: Container(
              decoration: AppDecorations.borderedDecoration(0, AppStyle.dividerColor.withOpacity(0.5), AppStyle.whiteColor),
              padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
              child: Text(
                '-',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: AppFontWeight.medium,color: AppStyle.blackTextColor),

              ),
            ),
          ),
          Obx(
              ()=> Text(
                controller.counter.value.toString(),
                style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: AppFontWeight.medium,color: AppStyle.blackTextColor),
              )
          ),
          InkWell(
            onTap: (){
              controller.increment(price,context);
            },
            child: Container(
              decoration: AppDecorations.borderedDecoration(0, AppStyle.dividerColor.withOpacity(0.5), AppStyle.whiteColor),
              padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
              child: Text(
                '+',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: AppFontWeight.medium,color: AppStyle.blackTextColor),
              ),
            ),
          ),

        ],
      ),
    );
  }
}
