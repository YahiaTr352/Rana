import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';

class DetailItemWidget extends StatelessWidget {
  final String firstText;
  final String secondText;
  final double space;
  final bool isVisible;
  const DetailItemWidget({required this.firstText,required this.secondText,this.space=0,required this.isVisible});

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: isVisible,
      child: Row(
        children: [
          Text(firstText,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.secondaryColor),
          ),
          Visibility(
            visible: space!=0,
            child: SizedBox(width: space,),
          ),
          Expanded(
            child: Text(
              secondText,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.blackTextColor,fontWeight: AppFontWeight.medium),
            ),
          ),
        ],
      ),
    );
  }
}
