import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/pager/list_view_pager.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'controllers/support_card_controller.dart';
import 'widgets/support_card_ticket_widget.dart';

class SupportCardPage extends StatelessWidget {
  const SupportCardPage();

  @override
  Widget build(BuildContext context) {
    SupportCardController controller = Get.put(SupportCardController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              "Support Card".tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium
              ),
            ),
            withTopPadding: true,
            trailingIcon: const SizedBox(),
            leadingIcon: Icon(Icons.arrow_back,color: AppStyle.blackTextColor,),
            trailingOnTap: () {},
            leadingOnTap: () => Get.back(),
          ),
          AppButton(
            text: 'Add New Ticket'.tr,
            borderColor: AppStyle.secondaryColor,
            fillColor: AppStyle.whiteBackgroundColor,
            textColor: AppStyle.blackTextColor,
            height: 55,
            withLoading: false,
            margin: EdgeInsets.symmetric(vertical: 10,horizontal: 18),
            onTap: ()async=> controller.navigateToAddAddress(),
            moreWidget: Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: Icon(Icons.add_circle_rounded,color: AppStyle.boldGreyTextColor),
            ),
          ),
          Expanded(
            child: Obx(
                ()=> !controller.cardsLoading?ListViewPager(
                  pageDataLimit: 12,
                  scrollController: controller.scrollController,
                  data: controller.cards,
                  onRefresh: ()=> controller.loadSupportCardData(),
                  onEndOfPage: ()=> controller.loadSupportCardDataAgain(),
                  shimmerWidget: SkeletonWidget(height: 55,radius: 0,),
                  buildWidget: (index){
                    return SupportCardTicketWidget(
                         supportCard: controller.cards[index],
                    );
                  },
                  page: controller.page,
                  separatorWidget: const SizedBox(height: 15,),
                ): SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: ListView.separated(
                    itemCount: 8,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 18,vertical: 10),
                    clipBehavior: Clip.none,
                    itemBuilder: (context,index){
                      return SkeletonWidget(height: 55,radius: 0);
                    },
                    separatorBuilder: (context,index){
                      return const SizedBox(height: 15,);
                    },
                  ),
                )
            ),
          ),
        ],
      ),
    );
  }
}
