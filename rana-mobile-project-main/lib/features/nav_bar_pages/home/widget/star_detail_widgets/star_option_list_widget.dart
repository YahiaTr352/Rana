import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/icon_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StarOptionListWidget extends StatelessWidget {
  const StarOptionListWidget();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(color: AppStyle.dividerColor.withOpacity(0.5),height: 0,),
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: IconTextButtonWidget(
                    text: 'filters'.tr,
                    textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                    icon: Assets.icons.filterIcon.svg(),
                    padding: 12,
                  ),
                ),
              ),
              VerticalDivider(
                color: AppStyle.dividerColor.withOpacity(0.5),
                width: 1,
              ),
              Expanded(
                child: Center(
                  child: IconTextButtonWidget(
                    text: 'sort'.tr,
                    textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                    icon: Assets.icons.arrowIcon.svg(),
                    padding: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(color: AppStyle.dividerColor.withOpacity(0.5),height: 0,),
      ],
    );
  }
}
