import 'package:rana/core/constants/enum.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_text_feild.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/cart/cart/cart_controller.dart';

class CartCouponSectionWidget extends StatelessWidget {
  const CartCouponSectionWidget();

  @override
  Widget build(BuildContext context) {
    CartController controller = Get.find();
    return Container(
      decoration: AppDecorations.borderedDecoration(0,AppStyle.secondaryColor,Colors.transparent,borderWidth: 0.5),
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: Center(
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: AppTextField(
                  controller.couponCodeController,
                  hint: 'Enter your coupon code'.tr,
                  type: FieldTypeEnum.BorderLess,
                ),
              ),
            ),
            AppButton(
              text: "Apply Coupon".tr,
              onTap: ()async => controller.applyCouponLoading?null:controller.applyCoupon(),
              moreWidget: Obx(
                    ()=> controller.applyCouponLoading?SizedBox(
                  width: 20,
                  height: 15,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    child: CircularProgressIndicator(color: AppStyle.whiteColor,strokeWidth: 2),
                  ),
                ):SizedBox(),
              ),
              margin: EdgeInsets.zero,
              enabled: true,
              withLoading: false,
              radius: 0,
              height: 50,
              padding: EdgeInsets.symmetric(horizontal: 10),
            ),
          ],
        ),
      ),
    );
  }
}
