import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import '../../controllers/reviews_controller.dart';

class TotalReviewsWidget extends StatelessWidget {
  const TotalReviewsWidget();

  @override
  Widget build(BuildContext context) {
    ReviewsController controller = Get.find();
    return Obx(
        ()=> !controller.reviewsListLoading&&controller.reviews.isEmpty?const SizedBox():
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18,vertical: 10),
          child: Row(
            children: [
              Obx(
                 () => Text(
                  controller.average.value.toStringAsFixed(1),
                  style: TextStyle(fontSize: 50, color: AppStyle.blackTextColor),
                ),
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingBar(
                    initialRating: controller.average.value,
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
                    itemPadding: EdgeInsets.symmetric(horizontal: 1.0),
                    onRatingUpdate: (rating){

                    },
                  ),
                  const SizedBox(height: 5,),
                  Obx(
                     () => Text(
                      "${controller.totalReviews.value.toString()}"+"reviews".tr,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .copyWith(color: AppStyle.greyTextColor),
                    ),
                  ),
                ],
              )
            ],
          ),
        )
    );
  }
}
