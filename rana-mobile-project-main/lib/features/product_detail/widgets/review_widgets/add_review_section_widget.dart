import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:rana/core/constants/enum.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/app_text_feild.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/controllers/reviews_controller.dart';

class AddReviewSectionWidget extends StatelessWidget {


  @override
  Widget build(BuildContext context) {
    ReviewsController controller = Get.find();
    return Container(
      decoration: AppDecorations.shadowDecoration(AppStyle.whiteColor, AppStyle.dividerColor.withOpacity(0.15), 5),
      padding: EdgeInsets.symmetric(horizontal: 25,vertical: 20),
      width: Get.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RatingBar(
            initialRating: controller.rate.value,
            direction: Axis.horizontal,
            allowHalfRating: false,
            itemCount: 5,
            itemSize: 36,
            ratingWidget: RatingWidget(
              full: Icon(Icons.star,color: AppStyle.goldColor,),
              half: Icon(Icons.star_half_outlined,color: AppStyle.goldColor,),
              empty: Icon(Icons.star,color: AppStyle.lightGreyColor),
            ),
            itemPadding: EdgeInsets.symmetric(horizontal: 2),
            onRatingUpdate: (rate){
              controller.rate.value = rate;
            },
          ),
          const SizedBox(
            height: 20,
          ),
          Container(
            decoration: AppDecorations.borderedDecoration(5, AppStyle.dividerColor, Colors.transparent),
            padding: EdgeInsets.all(10),
            child: Obx(
                    ()=> AppTextField(
                  controller.comment,
                  hint: 'type here'.tr,
                  type: FieldTypeEnum.BorderLess,
                  minLine: 3,
                  maxLine: 5,
                  errorText: controller.commentError.isNotEmpty? controller.commentError :null,
                )
            ),
          ),
          Obx(
                  ()=> Visibility(
                visible: controller.errorLabel.isNotEmpty,
                child: Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    controller.errorLabel,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.redColor),
                  ),
                ),
              )
          ),
          const SizedBox(
            height: 20,
          ),
          AppButton(
            text: "Send".tr,
            onTap: ()async => controller.addReview(),
            margin: EdgeInsets.zero,
            enabled: true,
            withLoading: true,
            radius: 5,
          ),
        ],
      ),
    );
  }
}
