import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import '../cart_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartVerticalCounter extends StatelessWidget {
  final RxInt count;
  final RxBool isLoading;
  final VoidCallback increment;
  final VoidCallback decrement;
  CartVerticalCounter({required this.count,required this.increment,required this.decrement,required this.isLoading});


  Widget CounterItemWidget({required Widget child,required VoidCallback onTap}){
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: AppDecorations.circularBorderDecoration(AppStyle.secondaryColor),
        alignment: Alignment.center,
        width: 25,
        height: 25,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CounterItemWidget(
          child: Text(
            '+',
            style: Get.theme.textTheme.titleSmall!.copyWith(color: AppStyle.primaryColor),
          ),
          onTap: increment
        ),
        Obx(
            ()=> Text(
              count.value.toString(),
              style: Get.theme.textTheme.bodyLarge!.copyWith(color: AppStyle.primaryColor),
            ),
        ),
        CounterItemWidget(
          child: Obx(
             ()=> isLoading.value?Padding(
               padding: const EdgeInsets.all(7),
               child: CircularProgressIndicator(strokeWidth: 2,),
             ):count.value==1?
              Icon(Icons.delete_outline_rounded,color: AppStyle.primaryColor,size: 16,):
              Text(
                '-',
                style: Get.theme.textTheme.titleSmall!.copyWith(color: AppStyle.primaryColor),
              )
          ),
          onTap: decrement
        ),
      ],
    );
  }
}
