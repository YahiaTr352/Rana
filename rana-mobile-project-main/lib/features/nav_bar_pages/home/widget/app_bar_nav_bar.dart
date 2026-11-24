import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/style/style.dart';

class AppBarNavBar extends StatelessWidget {
  const AppBarNavBar({
    Key? key,
    required this.centerWidget,
    required this.leadingIcon,
    required this.trailingIcon,
    required this.leadingOnTap,
    required this.trailingOnTap,
    this.withTopPadding= false
  }) : super(key: key);
  final Widget centerWidget;
  final Widget leadingIcon;
  final Widget trailingIcon;
  final VoidCallback? leadingOnTap;
  final VoidCallback trailingOnTap;
  final bool withTopPadding;


  @override
  Widget build(BuildContext context) {
    return Container(
        color: AppStyle.whiteColor,
        padding: EdgeInsets.only(top: Get.mediaQuery.viewPadding.top+10,),
        child: Column(
          children: [
            Visibility(
              visible: withTopPadding,
              child: const SizedBox(height: 10),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  InkWell(
                      onTap: leadingOnTap,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: leadingIcon,
                    ),
                  ),
                  const SizedBox(width: 6),
                  centerWidget,
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: trailingOnTap,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: trailingIcon,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Divider(
              height: 0,
              color: AppStyle.dividerColor,
            )
          ],
        ),
    );
  }
}
