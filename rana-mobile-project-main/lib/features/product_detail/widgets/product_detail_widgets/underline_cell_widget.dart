import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';


class UnderlineCellWidget extends StatelessWidget {
  String title;
  String value;
  bool isVisible;
  VoidCallback onTap;
  UnderlineCellWidget({required this.value,required this.title,required this.isVisible,required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: isVisible,
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.secondaryColor,),
          ),
          Flexible(
            child: InkWell(
              onTap: onTap,
              child: Container(
                decoration: AppDecorations.oneSideBorderDecoration(
                  AppStyle.primaryColor,bottom: true,width: 2
                ),
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppStyle.primaryColor,
                    fontWeight: AppFontWeight.medium
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
