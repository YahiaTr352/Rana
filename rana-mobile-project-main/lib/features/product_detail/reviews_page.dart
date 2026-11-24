import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:rana/core/constants/role.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/error_widget.dart';
import 'package:rana/core/widgets/pager/list_view_pager.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/controllers/reviews_controller.dart';
import 'package:rana/features/product_detail/shimmer/reviews/review_shimmer.dart';
import 'package:rana/features/product_detail/widgets/review_widgets/review_list_item_widget.dart';
import 'widgets/review_widgets/add_review_section_widget.dart';
import 'widgets/review_widgets/total_reviews_widget.dart';

class ReviewsPage extends StatelessWidget {
  const ReviewsPage();

  @override
  Widget build(BuildContext context) {
    ReviewsController controller = Get.put(ReviewsController());
    return RefreshIndicator(
      onRefresh: ()async=> controller.loadReviewsListData(),
      child: Scaffold(
        body: Column(
          children: [
            AppBarNavBar(
              centerWidget: Text(
                "Rating".tr,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: AppStyle.blackTextColor,
                    fontWeight: AppFontWeight.medium
                ),
              ),
              withTopPadding: true,
              trailingIcon: SizedBox(width: 35,height: 35,),
              leadingIcon: Icon(Icons.arrow_back,color: AppStyle.blackTextColor,),
              trailingOnTap: () {},
              leadingOnTap: () => Get.back(),
            ),
            TotalReviewsWidget(),
            Expanded(
              child: Obx(
                   (){
                     if(controller.reviewsListLoading){
                       return AnimationLimiter(
                         child: ListView.separated(
                           physics: NeverScrollableScrollPhysics(),
                           itemCount: 5,
                           shrinkWrap: true,
                           padding: EdgeInsets.symmetric(horizontal: 18,vertical: 10),
                           clipBehavior: Clip.none,
                           itemBuilder: (context,index){
                             return ItemAnimation(
                               elementCount: 5,
                               index: index,
                               child: ReviewShimmer(),
                             );
                           },
                           separatorBuilder: (context,index){
                             return Divider(
                               color: AppStyle.dividerColor.withOpacity(0.5),
                               height: 40,
                             );
                           },
                         ),
                       );
                    }else if(!controller.reviewsListLoading&&controller.reviews.isNotEmpty){
                      return ListViewPager(
                         pageDataLimit: 5,
                         scrollController: controller.scrollController,
                         data: controller.reviews,
                         onRefresh: ()=> controller.loadReviewsListData(),
                         onEndOfPage: ()=> controller.loadReviewsDataAgain(),
                         shimmerWidget: ReviewShimmer(),
                         buildWidget: (index){
                           return ReviewListItemWidget(review: controller.reviews[index]);
                         },
                         separatorWidget: Divider(
                           color: AppStyle.dividerColor.withOpacity(0.5),
                           height: 40,
                         ),
                         page: controller.page,
                       );
                    }else if(!controller.reviewsListLoading&&controller.reviews.isEmpty){
                      return AppErrorWidget(
                        error: 'No Reviews Found Until Now'.tr,
                        onTap: ()=> controller.loadReviewsListData(),
                      );
                    }else{
                       return const SizedBox();
                     }
                  }
              ),
            ),
            const SizedBox(height: 20,),
            controller.appController.role==Role.guest?SizedBox():AddReviewSectionWidget()
          ],
        ),
      ),
    );
  }
}
