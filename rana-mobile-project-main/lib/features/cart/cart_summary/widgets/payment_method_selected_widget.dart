import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/features/cart/cart_summary/cart_summary_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/style/style.dart';

class PaymentMethodSelectedWidget extends StatelessWidget {
  const PaymentMethodSelectedWidget();

  @override
  Widget build(BuildContext context) {
    CartSummaryController controller = Get.find();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Payment Type'.tr,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: AppStyle.blackTextColor,
                fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15,),
          Obx(
              ()=> ListView.separated(
                itemCount: controller.paymentMethods.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemBuilder: (context,index){
                  return InkWell(
                    onTap: ()=> controller.paymentMethodOnTap(controller.paymentMethods[index]),
                    child: Container(
                      width: double.infinity,
                      decoration: AppDecorations.borderedDecoration(
                          5,
                          controller.paymentMethodSelected==controller.paymentMethods[index]?AppStyle.primaryColor:AppStyle.lightGreyColor,
                          AppStyle.whiteColor),
                      padding: EdgeInsets.symmetric(horizontal: 10,vertical: 15),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: Radio(
                              value: controller.paymentMethodSelected,
                              groupValue: controller.paymentMethods[index],
                              onChanged: (val) => controller.paymentMethodOnTap(val!),
                              fillColor: MaterialStateColor.resolveWith(
                                 (Set<MaterialState> states) {
                                  if (states.contains(MaterialState.selected)) {
                                    return AppStyle.primaryColor;
                                  }
                                  return AppStyle.lightGreyColor;
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 10,),
                          Assets.icons.stripIcon.image(height: 35,fit: BoxFit.fill),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (context,index){
                  return SizedBox(height: 12,);
                },
              )
          ),
        ],
      ),
    );
  }
}
