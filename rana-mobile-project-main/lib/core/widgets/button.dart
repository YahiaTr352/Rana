import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/loading.dart';

class AppButton extends StatelessWidget {
  final String text;
  final Future Function() onTap;
  final bool enabled;
  final bool withLoading;
  final EdgeInsets margin;
  final EdgeInsets padding;
  final TextStyle? style;
  final double? height;
  final double? width;
  final double radius;
  final Color borderColor;
  final Color? fillColor;
  final Color? textColor;
  final Widget? moreWidget;

  AppButton(
      {Key? key,
      required this.text,
      required this.onTap,
      this.enabled = true,
      this.style,
      this.height = 45,
      this.width,
      this.withLoading = true,
      this.radius=0,
      this.fillColor,
      this.textColor,
      this.borderColor= AppStyle.primaryColor,
      this.moreWidget,
      this.padding= EdgeInsets.zero,
      this.margin = const EdgeInsets.symmetric(horizontal: 16)});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (withLoading) {
          Loading.overlayLoading();
          await onTap();
        } else {
          onTap();
        }
      },
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: enabled
              ? fillColor??Get.theme.primaryColor
              : Get.theme.colorScheme.onPrimary,
          border: Border.all(color: enabled?borderColor??textColor??AppStyle.primaryColor:AppStyle.lightGreyTextColor)
        ),
        alignment: Alignment.center,
        padding: padding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Visibility(
              visible: moreWidget!=null,
              child: moreWidget??SizedBox(),
            ),
            Text(
              text,
              style: style ??
                  TextStyle(
                    color: enabled
                        ? textColor?? AppStyle.whiteColor
                        : textColor?? AppStyle.greyColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
