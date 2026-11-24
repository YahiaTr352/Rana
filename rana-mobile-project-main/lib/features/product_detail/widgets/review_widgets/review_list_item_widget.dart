import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/expanded_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:rana/features/product_detail/models/rate_model.dart';

class ReviewListItemWidget extends StatelessWidget {
  final ReviewModel review;
  const ReviewListItemWidget({required this.review});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CachedImageWidget(
          imageUrl: review.avatar,
          width: 50,
          height: 50,
          isCircular: true,
        ),
        const SizedBox(width: 10,),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
              review.userName,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: RatingBar(
                      initialRating: review.rating,
                      direction: Axis.horizontal,
                      allowHalfRating: true,
                      ignoreGestures: true,
                      itemCount: 5,
                      itemSize: 17,
                      ratingWidget: RatingWidget(
                        full: Icon(Icons.star,color: AppStyle.goldColor,),
                        half: Icon(Icons.star_half_outlined,color: AppStyle.goldColor,),
                        empty: Icon(Icons.star,color: AppStyle.lightGreyColor),
                      ),
                      itemPadding: EdgeInsets.symmetric(horizontal: 1.0),
                      onRatingUpdate: (rating){

                      },
                    ),
                  ),
                  Text(
                    review.time,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.greyTextColor),
                  ),
                ],
              ),
              const SizedBox(height: 5,),
              ExpandedTextWidget(
                text: review.comment,
                textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.blackTextColor,fontWeight: AppFontWeight.medium),
                expandedLength: 100,
              ),
            ],
          ),
        )
      ],
    );
  }
}
