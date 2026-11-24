import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BottomSheetWidget extends StatelessWidget {
  final String title;
  final Future<dynamic> Function() onTap;
  const BottomSheetWidget({required this.title,required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.shadowDecoration(AppStyle.whiteColor, AppStyle.dividerColor.withOpacity(0.3), 5),
      width: Get.width,
      height: 80,
      child: AppButton(
        text: title,
        onTap: onTap,
        margin: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
        enabled: true,
        withLoading: false,
      ),
    );
  }
}
