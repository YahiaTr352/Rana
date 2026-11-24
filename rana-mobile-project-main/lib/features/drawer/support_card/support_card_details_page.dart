import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'controllers/support_card_details_controller.dart';
import 'widgets/support_replay_list_item_widget.dart';
import 'widgets/typing_comment_section_widget.dart';


class SupportCardDetailPage extends StatelessWidget {
  const SupportCardDetailPage();
  @override
  Widget build(BuildContext context) {
    SupportCardDetailController controller = Get.put(SupportCardDetailController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              "support".tr,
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
          Expanded(
            child: SingleChildScrollView(
              reverse: true,
              child: Obx(
                ()=> ListView.separated(
                    itemCount: controller.replaysLoading?8:controller.replays.length,
                    padding: EdgeInsets.symmetric(horizontal: 18,vertical: 10),
                    physics: NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder: (context,index){
                      return controller.replaysLoading?
                        Align(alignment:index%3==0? AlignmentDirectional.topStart:AlignmentDirectional.topEnd,child: SkeletonWidget(width: 220,height: 50.0 + Random().nextInt(60),)):
                        SupportReplayListItemWidget(
                          isSender: controller.replays[index].userId==controller.appController.user.id?true:false,
                          replayModel: controller.replays[index],
                          showDate: controller.showMessageDate(index),
                        );
                    },
                    separatorBuilder: (context,index){
                      return const SizedBox(height: 8,);
                    },
                  )
              )
            ),
          ),
          TypingCommentSectionWidget()
        ],
      ),
    );
  }
}
