import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileBackground extends StatelessWidget {
  const ProfileBackground();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: Get.height*0.5,
          color: AppStyle.primaryColor,
        ),
        Container(
          height: Get.height*0.5,
          color: AppStyle.lightBackgroundColor,
        ),
      ],
    );
  }
}
