import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import 'package:rana/features/product_detail/controllers/product_controller.dart';

class ProductNameAndRatingSectionWidget extends StatelessWidget {
  final String tag;
  const ProductNameAndRatingSectionWidget({required this.tag});

  @override
  Widget build(BuildContext context) {
    ProductController controller = Get.find(tag: tag);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.detail.name,
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(color: AppStyle.blackTextColor),
          ),
          const SizedBox(height: 8,),
          Row(
            children: [
              RatingBar(
                initialRating: controller.detail.rating,
                direction: Axis.horizontal,
                allowHalfRating: true,
                ignoreGestures: true,
                itemCount: 5,
                itemSize: 24,
                ratingWidget: RatingWidget(
                  full: Icon(Icons.star,color: AppStyle.goldColor,),
                  half: Icon(Icons.star_half_outlined,color: AppStyle.goldColor,),
                  empty: Icon(Icons.star,color: AppStyle.lightGreyColor),
                ),
                itemPadding: EdgeInsets.symmetric(horizontal: 2.0),
                onRatingUpdate: (rating){

                },
              ),
              const SizedBox(width: 12,),
              Text(
                '(${controller.detail.ratingCount})',
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.boldGreyTextColor),
              ),
              const Spacer(),
              InkWell(
                onTap: ()=> controller.favOnTap(context),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Obx(
                          ()=> controller.favProduct?
                      Assets.icons.loveIcon.svg(color: AppStyle.favoriteColor,width: 22,height: 22):
                      Assets.icons.loveOutlineIcon.svg(color: AppStyle.favoriteColor,width: 22,height: 22)
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
