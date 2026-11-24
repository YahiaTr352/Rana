import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/nav_bar_pages/home/controllers/home_controller.dart';
import 'product_list_item_widget.dart';

class MostSellerWidget extends StatelessWidget {
  const MostSellerWidget();

  @override
  Widget build(BuildContext context) {
    HomePageController controller = Get.find();
    return Obx(
        ()=> Visibility(
          visible: !(!controller.bestSellerProductsLoading&&controller.bestSellerProducts.isEmpty),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(horizontal: 15,vertical: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'most seller'.tr,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8,),
                SizedBox(
                  height: 165,
                  child: ListView.separated(
                    itemCount: controller.bestSellerProductsLoading?6:controller.bestSellerProducts.length,
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context,index){
                      return controller.bestSellerProductsLoading?SkeletonWidget(width: 115,height: 165,radius: 0,):
                      ProductListItemWidget(
                        productName: controller.bestSellerProducts[index].name,
                        imageUrl: controller.bestSellerProducts[index].thumbnailImage,
                        productId: controller.bestSellerProducts[index].id,
                      );
                    },
                    separatorBuilder: (context,index){
                      return const SizedBox(width: 10,);
                    },
                  ),
                ),
              ],
            ),
          ),
        )
    );
  }
}
