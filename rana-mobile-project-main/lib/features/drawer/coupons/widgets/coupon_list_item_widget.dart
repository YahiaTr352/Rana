import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/drawer/coupons/models/coupon_model.dart';
import 'package:rana/features/product_detail/product_details_page.dart';

class CouponListItemWidget extends StatelessWidget {
  final CouponModel coupon;
  final AppController appController;
  const CouponListItemWidget({required this.coupon,required this.appController});

  @override
  Widget build(BuildContext context) {

    return Stack(
      children: [
        Assets.images.couponCardImage.svg(
            width: Get.width,
          height: coupon.products==null?210:280,
          fit: BoxFit.fill
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 60,vertical: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Rana Secret Coupon".tr,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppStyle.primaryColor,
                ),
              ),
              const SizedBox(height: 10,),
              Row(
                children: [
                  Text(
                    "Code:".tr +" ${coupon.code}",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppStyle.blackTextColor,
                    ),
                  ),
                  const SizedBox(width: 10,),
                  InkWell(
                    onTap: ()async
                    {
                      await Clipboard.setData(ClipboardData(text: coupon.code));
                      appController.showToast(context, message: 'Copied to clipboard'.tr,status: ToastStatus.success);
                    },
                    child: Icon(Icons.copy),
                  )
                ],
              ),
              const SizedBox(height: 5,),
              Text(
                coupon.discountType=='amount'?'${appController.getPriceAfterCurrency(double.tryParse(coupon.discount.toString())!)} OFF':
                    "${coupon.discount}% OFF",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppStyle.lightBlackColor,
                ),
              ),
              const SizedBox(height: 10,),
              coupon.products!=null?SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for(int i=0;i<coupon.products!.length;i++)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: InkWell(
                          onTap: (){
                            Get.to(ProductDetailsPage(tag: coupon.products![i].id.toString()),arguments: {'endPoint':coupon.products![i].id.toString()});
                          },
                          child: CachedImageWidget(
                            imageUrl: coupon.products![i].thumbnailImg,
                            width: 50,
                            height: 80,
                            loadingHeight: 80,
                            fit: BoxFit.contain,
                          ),
                        ),
                      )
                  ],
                ),
              ): SizedBox(),
              Visibility(
                  visible: coupon.products!=null,
                  child: const SizedBox(height: 10,)),
              Row(
                children: [
                  Text(
                    'Start Date:'.tr,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppStyle.primaryColor),
                  ),
                  Text(
                    ' ${coupon.startDate}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppStyle.lightBlackColor),
                  ),
                ],
              ),
              const SizedBox(height: 10,),
              Row(
                children: [
                  Text(
                    'End Date:'.tr,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppStyle.primaryColor),
                  ),
                  Text(
                    ' ${coupon.endDate}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppStyle.lightBlackColor),
                  ),
                ],
              ),
              Visibility(
                visible: coupon.products==null,
                child: const SizedBox(height: 10,),
              ),
              Visibility(
                visible: coupon.products==null,
                child: Text(
                  'The coupon is applied to the entire cart'.tr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppStyle.redColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
