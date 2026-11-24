import 'package:rana/core/routes.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/features/cart/done/done_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';

class OrderOrderPage extends StatelessWidget {
  const OrderOrderPage();
  @override
  Widget build(BuildContext context) {
    DoneController controller = Get.put(DoneController());
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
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
              leadingIcon: SizedBox(width: 35,height: 35,),
              trailingOnTap: () {},
              leadingOnTap: () {},
            ),
            const SizedBox(height: 100,),
            Lottie.asset(
              controller.lottiePath,
              width: 150,
              height: 150,
              delegates: LottieDelegates(
                values: [
                  ValueDelegate.color(
                    const ['**'],
                    value: controller.success?AppStyle.greenColor:AppStyle.redColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Text(
              controller.title,
              style: Theme.of(context).textTheme.displayLarge!.copyWith(color: AppStyle.blackTextColor),
            ),
            const SizedBox(height: 15),
            Text(
              controller.body,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.greyTextColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 50),
            AppButton(
              text: 'continue shopping'.tr,
              onTap: ()async=> Nav.offAll(Pages.navBar),
              margin: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
              enabled: true,
              withLoading: false,
              radius: 5,
            ),
            const SizedBox(height: 50,),
          ],
        ),
      ),
    );
  }
}
