import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';

class TimerItemWidget extends StatelessWidget {
  final String title;
  final String value;
  const TimerItemWidget({required this.title,required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineLarge!.copyWith(color: AppStyle.primaryColor),
          ),
          const SizedBox(height: 2,),
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(color: AppStyle.secondaryColor,fontWeight: AppFontWeight.medium),
          ),
        ],
      ),
    );
  }
}
