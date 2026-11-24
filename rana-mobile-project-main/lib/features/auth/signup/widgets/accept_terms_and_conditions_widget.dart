import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/utils/url_launcher.dart';

class AcceptTermsAndConditionsWidget extends StatelessWidget {
  final Function(bool) onAccept;
  AcceptTermsAndConditionsWidget({required this.onAccept});


  Rx<bool> selected = Rx(false);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){
        selected.value = !selected.value;
        onAccept(selected.value);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Obx(
                ()=> Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                      color: selected.value?AppStyle.primaryColor:Colors.white,
                      border: Border.all(color: selected.value?AppStyle.primaryColor:AppStyle.greyColor)
                  ),
                  child: selected.value? const Icon(Icons.check,color: Colors.white,size: 18,):const SizedBox(),
                )
            ),

            const SizedBox(width: 6,),
            Expanded(
              child: Wrap(
                direction: Axis.horizontal,
                children: [
                  Text(
                    'to continue accept terms and conditions, '.tr,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.lightBlackColor),
                  ),
                  InkWell(
                    onTap: ()=> UrlLauncher.openLauncher('https://ranasecret.com/privacy-policy', context),
                    child: Text(
                      'Read more'.tr,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppStyle.primaryColor,
                          decoration: TextDecoration.underline,
                          decorationColor: AppStyle.primaryColor
                      ),
                    ),
                  ),
                ],
              ),
            )

          ],
        ),
      ),
    );
  }
}
