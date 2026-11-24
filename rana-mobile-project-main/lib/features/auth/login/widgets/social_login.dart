import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SocialLogin extends StatelessWidget {
  final Widget icon;
  final Function() onTap;
  const SocialLogin({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 50,
        width: 50,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Get.theme.primaryColor),
        ),
        child: icon,
      ),
    );
  }
}
