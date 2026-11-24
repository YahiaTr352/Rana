import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/expanded_text_widget.dart';
import 'package:rana/features/cart/cart/cart_controller.dart';
import 'package:rana/features/cart/cart_summary/shimmer/summary_shimmer.dart';
import 'package:rana/features/cart/cart_summary/widgets/payment_method_selected_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'cart_summary_controller.dart';

class CartSummaryPage extends StatelessWidget {
  const CartSummaryPage();

  @override
  Widget build(BuildContext context) {
    CartSummaryController controller = Get.put(CartSummaryController());
    CartController cartController = Get.put(CartController());
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'Shopping Information'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.primaryColor,
                  fontWeight: AppFontWeight.medium
              ),
            ),
            trailingIcon: SizedBox(width: 35,height: 35,),
            leadingIcon: Icon(Icons.arrow_back),
            trailingOnTap: () {},
            leadingOnTap: () {Get.back();},
          ),
          const SizedBox(height: 25,),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Obx(
                  (){
                    if(!controller.summeryLoading){
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Summary'.tr,
                            style: Theme.of(context).textTheme.titleLarge!.copyWith(
                              color: AppStyle.blackTextColor,
                              fontWeight: AppFontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20,),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'products'.tr,
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                              ),
                              Text(
                                'Total amount'.tr,
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightBlackColor),
                              ),
                            ],
                          ),

                          Divider(
                            color: AppStyle.lightGreyColor,
                            height: 30,
                          ),

                          Expanded(
                            child: SingleChildScrollView(
                              physics: AlwaysScrollableScrollPhysics(),
                              child: ListView.separated(
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: cartController.cartList.length,
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemBuilder: (context,index){
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      CachedImageWidget(
                                        imageUrl: cartController.cartList[index].productThumbnailImage,
                                        width: 50,
                                        height: Get.height*0.07,
                                        fit: BoxFit.cover,
                                      ),
                                      const SizedBox(width: 15,),
                                      Expanded(
                                        child: Text(
                                          cartController.cartList[index].productName,
                                          style: Theme.of(context).textTheme.titleSmall,
                                        ),
                                      ),
                                      const SizedBox(width: 20,),
                                      Text(
                                        (cartController.cartList[index].count.value*controller.appController.getPriceAfterCurrencyValue(cartController.cartList[index].price)).toStringAsFixed(2)
                                            +controller.appController.selectedCurrency.symbol,
                                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.primaryColor),
                                      ),
                                    ],
                                  );
                                },
                                separatorBuilder: (context,index){
                                  return SizedBox(height: 15,);
                                },
                              ),
                            ),
                          ),

                          Divider(
                            color: AppStyle.lightGreyColor,
                            height: 30,
                          ),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Products price'.tr,
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                              ),
                              Text(
                                controller.appController.getPriceAfterCurrency(controller.summary.subTotal),
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightBlackColor),
                              ),
                            ],
                          ),
                          Divider(
                            color: AppStyle.lightGreyColor,
                            height: 30,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Shipment cost'.tr,
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                              ),
                              Text(
                                controller.appController.getPriceAfterCurrency(controller.summary.shippingCost),
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightBlackColor),
                              ),
                            ],
                          ),
                          Divider(
                            color: AppStyle.lightGreyColor,
                            height: 30,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Discount'.tr,
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                              ),
                              Text(
                                controller.appController.getPriceAfterCurrency(controller.summary.discount), 
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightBlackColor),
                              ),
                            ],
                          ),
                          Divider(
                            color: AppStyle.lightGreyColor,
                            height: 30,
                          ),
                          Visibility(
                            visible: controller.summary.couponApplied,
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'With coupon'.tr,
                                      style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                                    ),
                                    controller.summary.couponApplied?
                                        Icon(Icons.check,color: AppStyle.greenColor,):
                                    const SizedBox(),
                                  ],
                                ),
                                const SizedBox(height: 20,),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Coupon code'.tr,
                                      style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                                    ),
                                    Text(
                                      controller.summary.couponCode.toString(),
                                      style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightBlackColor),
                                    ),
                                  ],
                                ),
                                Divider(
                                  color: AppStyle.lightGreyColor,
                                  height: 30,
                                ),
                              ],
                            ),
                          ),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tax'.tr,
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                              ),
                              Text(
                                controller.appController.getPriceAfterCurrency(controller.summary.tax),
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightBlackColor),
                              ),
                            ],
                          ),
                          Divider(
                            color: AppStyle.lightGreyColor,
                            height: 30,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total'.tr,
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightGreyTextColor),
                              ),
                              Text(
                                controller.appController.getPriceAfterCurrency(controller.summary.grandTotal),
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.lightBlackColor),
                              ),
                            ],
                          ),
                          Divider(
                            color: AppStyle.lightGreyColor,
                            height: 30,
                          ),
                        ],
                      );
                    }else{
                      return SummaryShimmer();
                    }
                  }
              ),
            ),
          ),

          const SizedBox(height: 15,),
          PaymentMethodSelectedWidget(),
          const SizedBox(height: 15,),
          AppButton(
            text: 'Confirm Payment'.tr,
            onTap: () async => controller.confirmPayment(context),
            margin: EdgeInsets.symmetric(horizontal: 20,vertical: 20),
            enabled: true,
            withLoading: true,
            radius: 5,
          ),
        ],
      ),
    );
  }
}
