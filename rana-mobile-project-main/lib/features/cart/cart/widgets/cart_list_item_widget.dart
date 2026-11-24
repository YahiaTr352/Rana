import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/price_discount_widget.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/cart/cart/cart_controller.dart';
import 'package:rana/features/cart/cart/models/cart_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/product_details_page.dart';
import '../../../../core/widgets/dialog_helper.dart';
import 'cart_vertical_counter.dart';

class CartListItemWidget extends StatelessWidget {
  final CartModel productModel;
  final int index;
  const CartListItemWidget({required this.productModel,required this.index});

  @override
  Widget build(BuildContext context) {
    CartController controller = Get.find();
    return InkWell(
      onTap: ()=> Get.to(ProductDetailsPage(tag: productModel.productId.toString()),arguments: {'endPoint':productModel.productId.toString()}),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 16),
        child: Row(
          children: [
            CachedImageWidget(
              imageUrl: productModel.productThumbnailImage,
              width: 100,
              height: Get.height*0.15,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 10,),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      productModel.category,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppStyle.lightGreyTextColor
                      ),
                    ),
                    const SizedBox(height: 5,),
                    Text(
                      productModel.productName,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: AppStyle.blackTextColor,
                        fontWeight: AppFontWeight.medium,
                        height: 1.8,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Visibility(
                      visible: productModel.variation!=null,
                      child: Text(
                        productModel.variation??'',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: AppStyle.secondaryColor
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 5,),
                    PriceDiscountWidget(
                      price: controller.appController.getPriceAfterCurrency(productModel.price),
                      isBold: true,
                      hasDiscount: false,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 30,
              height: 100,
              child: CartVerticalCounter(
                isLoading: productModel.deleteLoading,
                count: productModel.count,
                increment:  ()=> controller.increment(productModel.count,productModel.upperLimit,productModel.price),
                decrement: !controller.deleteLoading.value?(){
                  if(productModel.count==1){
                    DialogHelper.showDialog(
                        title: "Delete Product".tr,
                        description: "Are sure you want to delete this product from your cart".tr,
                        titleActionFirst: 'Confirm'.tr,
                        titleActionSecond: 'Cancel'.tr,
                        onTapActionFirst: ()async {
                          controller.deleteCartItem(productModel, index, productModel.price * productModel.count.value);
                          Get.back();
                        },
                        onTapActionSecond: ()async => Get.back()
                    );
                  }else{
                    controller.decrement(productModel.count,productModel.price);
                  }
                }:(){
                  controller.appController.showToast(Get.context!, message: 'Please wait...'.tr,status: ToastStatus.warning);
                },
              ),
            ),
            const SizedBox(width: 3,),
          ],
        ),
      ),
    );
  }
}
