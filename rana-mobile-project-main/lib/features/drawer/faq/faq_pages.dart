import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/drawer/faq/faq_controller.dart';
import 'widgets/faq_list_item_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';

class FAQPages extends StatelessWidget {
  const FAQPages();

  @override
  Widget build(BuildContext context) {
    FAQController controller = Get.put(FAQController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              "faq".tr,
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
              child: Obx(
                  ()=> AnimationLimiter(
                    child: ListView.separated(
                      itemCount: controller.QALoading?10:controller.qaList.length,
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(horizontal: 18,vertical: 10),
                      clipBehavior: Clip.none,
                      itemBuilder: (context,index){
                        return controller.QALoading?
                        SkeletonWidget(height: 55,radius: 0,):
                        FAQListItemWidget(
                          title: controller.qaList[index].question,
                          description: controller.qaList[index].answer,
                        );
                      },
                      separatorBuilder: (context,index){
                        return const SizedBox(height: 15,);
                      },
                    ),
                  )
              ),
            ),
          ),
        ],
      ),
    );
  }
}
