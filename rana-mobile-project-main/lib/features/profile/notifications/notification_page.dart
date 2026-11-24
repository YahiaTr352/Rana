import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/widgets/error_widget.dart';
import 'package:rana/core/widgets/pager/list_view_pager.dart';
import 'package:rana/core/widgets/pagination/options/list_view.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/wishlist/models/wish_product_model.dart';
import '../../../core/style/style.dart';
import '../../../core/widgets/app_animation/item_animation.dart';
import 'models/notification_model.dart';
import 'notification_controller.dart';
import 'shimmer/notification_shimmer.dart';
import 'widgets/notification_widget.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage();

  @override
  Widget build(BuildContext context) {
    NotificationsController controller = Get.put(NotificationsController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'notifications'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium
              ),
            ),
            trailingIcon: SizedBox(width: 35,height: 35,),
            leadingIcon: Icon(Icons.arrow_back),
            trailingOnTap: () {},
            leadingOnTap: () {Get.back();},
          ),
          const SizedBox(
            height: 10,
          ),
          Expanded(
            child: ListViewPagination<NotificationModel>(
              tag: ControllersTags.notificationListTag,
              fetchApi: controller.loadNotificationsData,
              fromJson: (json) => NotificationModel.fromJson(json),
              initialLoading: ListView(
                children: [
                  for (int i = 0; i < 5; i++) Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8,horizontal: 15),
                    child: NotificationShimmer(),
                  )
                ],
              ),
              loading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 15),
                child: NotificationShimmer(),
              ),
              padding: EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index, length, notification) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 8,horizontal: 15),
                  child: ItemAnimation(
                    index: index,
                    elementCount: length,
                    child: NotificationWidget(notificationModel: notification,),
                  )),
            ),
          ),
          // Expanded(
          //   child: Obx(
          //        (){
          //         if(controller.notificationsLoading&&controller.notifications.isEmpty){
          //           return SingleChildScrollView(
          //             physics: AlwaysScrollableScrollPhysics(),
          //             child: AnimationLimiter(
          //               child: ListView.separated(
          //                 itemCount: 10,
          //                 shrinkWrap: true,
          //                 padding: EdgeInsets.only(left: 16,right: 16,bottom: 10),
          //                 clipBehavior: Clip.none,
          //                 itemBuilder: (context,index){
          //                   return ItemAnimation(
          //                     index: index,
          //                     elementCount: 10,
          //                     child: NotificationShimmer(),
          //                   );
          //                 },
          //                 separatorBuilder: (context,index){
          //                   return SizedBox(height: 10,);
          //                 },
          //               ),
          //             ),
          //           );
          //         }else if(!controller.notificationsLoading&&controller.notifications.isNotEmpty){
          //           return ListViewPager(
          //             pageDataLimit: 10,
          //             scrollController: controller.scrollController,
          //             data: controller.notifications,
          //             onRefresh: ()=> controller.loadNotificationsData(context),
          //             onEndOfPage: ()=> controller.loadNotificationsDataAgain(context),
          //             shimmerWidget: NotificationShimmer(),
          //             buildWidget: (index){
          //               return NotificationWidget(notificationModel: controller.notifications[index],);
          //             },
          //             page: controller.page,
          //             separatorWidget: const SizedBox(height: 5,),
          //           );
          //         }else if(!controller.notificationsLoading&&controller.notifications.isEmpty){
          //           return AppErrorWidget(
          //             error: 'No Notifications Found Until Now'.tr,
          //             onTap: ()=> controller.loadNotificationsData(context),
          //           );
          //         }else{
          //           return const SizedBox();
          //         }
          //       }
          //   ),
          // ),
          //
        ],
      ),
    );
  }
}
