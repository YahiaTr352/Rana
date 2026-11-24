import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/error_widget.dart';
import 'package:rana/features/cart/cart/cart_controller.dart';
import 'package:rana/features/product_detail/shimmer/product_detail/product_list_item_shimmer.dart';
import 'widgets/cart_coupon_section_widget.dart';
import 'widgets/cart_list_item_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../nav_bar_pages/nav_bar/controller.dart';
import '../widgets/total_price_widget.dart';

class CartPage extends StatelessWidget {
  const CartPage();
  @override
  Widget build(BuildContext context) {
    CartController controller = Get.put(CartController());
    return RefreshIndicator(
      onRefresh: () async => controller.loadCartData(context),
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  AppBarNavBar(
                    centerWidget: Text(
                      'Shopping Cart'.tr,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          color: AppStyle.blackTextColor,
                          fontWeight: AppFontWeight.medium
                      ),
                    ),
                    leadingIcon: const SizedBox(width: 35,height: 35,),
                    trailingIcon: const SizedBox(width: 35,height: 35,),
                    leadingOnTap: (){},
                    trailingOnTap: (){},
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Expanded(
                    child: Obx((){
                      if(!controller.cartLoading&&controller.cartList.isEmpty){
                        return AppErrorWidget(
                          error: 'The Cart Is Empty'.tr,
                          withButton: false,
                          onTap: ()=> controller.loadCartData(context),
                        );
                      }else{
                        return SingleChildScrollView(
                          physics: AlwaysScrollableScrollPhysics(),
                          child: AnimationLimiter(
                            child: ListView.separated(
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: controller.cartLoading?5:controller.cartList.length,
                              shrinkWrap: true,
                              padding: EdgeInsets.only(bottom: 10),
                              clipBehavior: Clip.none,
                              itemBuilder: (context,index){
                                return ItemAnimation(
                                    index: index,
                                    elementCount: controller.cartLoading?3:controller.cartList.length,
                                    child: controller.cartLoading?ProductListItemShimmer():CartListItemWidget(
                                      index: index,
                                      productModel: controller.cartList[index],
                                    )
                                );
                              },
                              separatorBuilder: (context,index){
                                return Container(
                                  height: 10,
                                  decoration: AppDecorations.fillDecoration(0, AppStyle.spacesColor),
                                );
                              },
                            ),
                          ),
                        );
                      }
                    }
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                const SizedBox(height: 10,),
                Obx(
                  ()=> Visibility(
                    visible: !controller.cartLoading&&controller.cartList.isNotEmpty,
                    child: CartCouponSectionWidget(),
                  ),
                ),
                const SizedBox(height: 15,),
                Obx(
                   ()=> TotalPriceWidget(isLoading: controller.cartLoading,
                     price: controller.appController.getPriceAfterCurrency(controller.cartProductsPrice),)
                ),
                AppButton(
                  text: "PROCEED TO SHIPPING".tr,
                  onTap: ()async => controller.navigationToShipment(),
                  margin: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
                  enabled: true,
                  withLoading: false,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
