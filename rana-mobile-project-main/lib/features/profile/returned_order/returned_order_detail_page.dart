
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/icon_text_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:rana/features/profile/returned_order/controller/returned_order_detail_controller.dart';
import 'package:rana/features/profile/returned_order/shimmer/returned_order_detail_shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/order_detail/item_list_item_widget.dart';

class ReturnedOrderDetailPage extends StatelessWidget {
  const ReturnedOrderDetailPage();

  @override
  Widget build(BuildContext context) {
    ReturnedOrderDetailController controller = Get.put(ReturnedOrderDetailController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'order details'.tr,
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
          const SizedBox(height: 10,),
          Obx(
                  ()=> controller.detailLoading?Expanded(child: ReturnedOrderDetailShimmer()):Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimationLimiter(
                          child: ListView.separated(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: controller.orderDetail.orderItems.length,
                            shrinkWrap: true,
                            padding: EdgeInsets.only(bottom: 10),
                            clipBehavior: Clip.none,
                            itemBuilder: (context,index){
                              return ItemAnimation(
                                index: index,
                                elementCount: controller.orderDetail.orderItems.length,
                                child: ItemListItemWidget(itemModel: controller.orderDetail.orderItems[index]),
                              );
                            },
                            separatorBuilder: (context,index){
                              return const SizedBox(height: 15,);
                            },
                          ),
                      ),
                      const SizedBox(height: 10,),
                      Text(
                        '#${controller.orderDetail.code}',
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.blackTextColor),
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      IconTextButtonWidget(
                        text: '${controller.orderDetail.date}',
                        textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
                        icon: Assets.icons.calenderIcon.svg(color: AppStyle.lightGreyTextColor,width: 8,height: 11),
                      ),
                      IconTextButtonWidget(
                        text: '${controller.orderDetail.status}',
                        textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
                        icon: Text(
                          'status'.tr+':',
                          style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      IconTextButtonWidget(
                        text: '${controller.orderDetail.productsCount}',
                        textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor),
                        icon: Text(
                          'Products Count'.tr+':',
                          style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      controller.orderDetail.shipment==''?Visibility(child: Text(''),visible: false,):
                      IconTextButtonWidget(
                        text: 'Click Here',
                        textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.lightGreyTextColor,    decoration: TextDecoration.underline,
                        ),
                        onTap: () async {
                          final Uri url = Uri.parse(controller.orderDetail.shipment);
                          if (!await launchUrl(url,mode: LaunchMode.externalNonBrowserApplication)) {
                          throw Exception('Could not launch url');
                          }
                        },
                        icon: Text(
                          'shipment'.tr+':',
                          style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                    ],
                  ),
                ),
              )
          )

        ],
      ),
    );
  }
}
