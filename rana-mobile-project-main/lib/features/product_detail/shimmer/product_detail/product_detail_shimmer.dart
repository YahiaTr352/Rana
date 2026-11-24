import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:rana/features/nav_bar_pages/home/widget/home/see_more_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/widgets/product_detail_widgets/more_detail_widget.dart';
import 'product_list_item_shimmer.dart';

class ProductDetailShimmer extends StatelessWidget {
  final bool? withoutBackButton;
  const ProductDetailShimmer({required this.withoutBackButton});

  @override
  Widget build(BuildContext context) {
    AppController controller =Get.find();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBarNavBar(
          centerWidget: Expanded(
            child: SkeletonWidget(height: 14,radius: 0,margin: EdgeInsetsDirectional.symmetric(horizontal: 20),),
          ),
          withTopPadding: true,
          trailingIcon: Icon(Icons.share,color: AppStyle.boldGreyTextColor,),
          leadingIcon: withoutBackButton!=null&&withoutBackButton==true?SizedBox(width: 20,height: 20,):Icon(Icons.arrow_back,color: AppStyle.blackTextColor,),
          trailingOnTap: () => controller.showToast(context, message: 'Please wait...'.tr),
          leadingOnTap: withoutBackButton!=null&&withoutBackButton==true?null:() => Get.back(),
        ),
        Center(
          child: SkeletonWidget(
            width: Get.width,
            height: 500,
            radius: 0,
          ),
        ),
        SizedBox(
            height: 95,
            child: ListView.separated(
              itemCount: 5,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
              itemBuilder: (context,index){
                return SkeletonWidget(
                  width: 50,
                  height: 70,
                  radius: 0,
                );
              },
              separatorBuilder: (context,index){
                return SizedBox(width: 10,);
              },
            ),
        ),
        const SizedBox(height: 10,),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20,),
              SkeletonWidget(
                width: Get.width*0.4,
                height: 10,
                radius: 0,
              ),
              const SizedBox(height: 10,),
              Row(
                children: [
                  SkeletonWidget(
                    width: Get.width*0.3,
                    height: 15,
                    radius: 0,
                  ),
                  const SizedBox(width: 10,),
                  SkeletonWidget(
                    width: 20,
                    height: 15,
                    radius: 0,
                  ),
                  const Spacer(),
                  SkeletonWidget(
                    width: 20,
                    height: 20,
                    radius: 0,
                  ),
                ],
              ),
              const SizedBox(height: 10,),
              Text(
                'description'.tr,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: AppFontWeight.bold,color: AppStyle.blackTextColor),
              ),
              const SizedBox(height: 12,),
              SkeletonWidget(
                height: 12,
                radius: 0,
              ),
              const SizedBox(height: 10,),
              SkeletonWidget(
                height: 12,
                radius: 0,
              ),
              const SizedBox(height: 10,),
              SkeletonWidget(
                height: 12,
                radius: 0,
              ),
              const SizedBox(height: 5,),
              // ProductMainDetailWidget(),
            ],
          ),
        ),
        const SizedBox(height: 10,),
        MoreDetailWidget(
          title: 'product reviews'.tr,
          onTap: ()=> controller.showToast(context, message: 'Please wait...'.tr)
        ),
        const SizedBox(height: 10,),
        SeeMoreWidget(
          title: 'new arrive'.tr,
          onTap: ()=> controller.showToast(context, message: 'Please wait...'.tr)
        ),
        const SizedBox(height: 10,),
        ListView.separated(
          itemCount: 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 15),
          clipBehavior: Clip.none,
          itemBuilder: (context,index){
            return ProductListItemShimmer();
          },
          separatorBuilder: (context,index){
            return const SizedBox(height: 10,);
          },
        ),
        const SizedBox(height: 120,),
      ],
    );
  }
}
