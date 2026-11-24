import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/features/cart/cart/cart_controller.dart';
import 'package:rana/features/cart/shipment_information/shipping_information_controller.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'widgets/shipment_method_selected_widget.dart';

class ShippingInformationPage extends StatelessWidget {
  const ShippingInformationPage();

  @override
  Widget build(BuildContext context) {
    ShippingInformationController controller = Get.put(ShippingInformationController());
    CartController cartController = Get.find();
    return Scaffold(
      body: SizedBox(
        height: Get.height,
        child: Column(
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
              child: ListView.separated(
                itemCount: cartController.cartList.length,
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemBuilder: (context,index){
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CachedImageWidget(
                        imageUrl: cartController.cartList[index].productThumbnailImage,
                        width: 100,
                        height: Get.height*0.12,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(width: 10,),
                      Expanded(child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(cartController.cartList[index].productName),
                      )),
                    ],
                  );
                },
                separatorBuilder: (context,index){
                  return SizedBox(height: 10,);
                },
              ),
            ),
            const SizedBox(height: 25,),
            ShipmentMethodSelectedWidget(),
            AppButton(
              text: 'Shopping Information'.tr,
              onTap: () async => controller.navigateToSummaryPage(context),
              margin: EdgeInsets.symmetric(horizontal: 20,vertical: 20),
              enabled: true,
              withLoading: true,
              radius: 5,
            ),
          ],
        ),
      ),
    );
  }
}
