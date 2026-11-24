import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class SideMenuItem extends StatelessWidget {
  final String itemName;
  final String icon;
  final TextStyle? titleStyle;
  final Function() onTap;
  final bool isSvg;

  const SideMenuItem(
      {Key? key,
      required this.itemName,
      this.titleStyle,
      required this.onTap,
      this.isSvg = true,
      required this.icon})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListTile(
        onTap: onTap,
        minLeadingWidth: 8,
        minVerticalPadding: 0,
        title: Text(
          itemName,
          style: titleStyle ?? Get.textTheme.titleMedium,
        ),
        leading: SizedBox(height: 20, width: 20, child: isSvg?SvgPicture.asset(icon,color: Color(0xffBBBBBB),):Image.asset(icon,color: Color(0xffBBBBBB),)),
      ),
    );
  }
}
