import 'package:rana/core/style/decorations.dart';
import 'package:flutter/material.dart';
import '../../core/style/style.dart';

class SocialDetailWidget extends StatelessWidget {
  final Widget icon;
  final String socialName;
  final Function() onTap;
  const SocialDetailWidget({super.key, required this.icon,required this.socialName, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 50,
        padding: EdgeInsets.symmetric(vertical: 5),
        decoration: AppDecorations.borderedDecoration(0, AppStyle.secondaryColor, Colors.transparent),
        child: Center(
            child: Row(mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(width: 10),
                Text(socialName)
              ],
            )),
      ),
    );
  }
}
