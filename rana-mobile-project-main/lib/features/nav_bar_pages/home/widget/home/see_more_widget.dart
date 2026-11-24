import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SeeMoreWidget extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const SeeMoreWidget({required this.title,required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
            ),
            Text(
              'View all'.tr,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.boldGreyTextColor),
            ),
          ],
        ),
      ),
    );
  }
}
