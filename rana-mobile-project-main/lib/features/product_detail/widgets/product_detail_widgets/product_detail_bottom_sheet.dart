import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/controllers/product_controller.dart';

import '../../../../core/style/style.dart';

class ProductDetailBottomSheet extends StatelessWidget {
  final String tag;
  const ProductDetailBottomSheet({required this.tag});

  @override
  Widget build(BuildContext context) {
    ProductController controller = Get.find(tag: tag);
    return Container(
      height: 80,
      padding: EdgeInsets.symmetric(horizontal: 20),
      decoration: AppDecorations.shadowDecoration(AppStyle.whiteColor, AppStyle.dividerColor.withOpacity(0.15), 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: AppButton(
              text: "add to cart".tr,
              withLoading: true,
              enabled: false,
              onTap: ()async {controller.addProductToCart(context);},
              margin: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              text: "buy now".tr,
              onTap: ()async {controller.buyProductNow(context);},
              margin: EdgeInsets.zero,
              enabled: true,
              withLoading: true,
            ),
          ),
        ],
      ),
    );
  }
}
