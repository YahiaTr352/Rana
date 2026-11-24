import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';

class OrderDataWidget extends StatelessWidget {
  final String title;
  final String value;
  final CrossAxisAlignment crossAxisAlignment;
  final TextAlign textAlign;
  final TextStyle style;
  const OrderDataWidget({required this.value,required this.style,required this.title,required this.crossAxisAlignment,required this.textAlign});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall!.copyWith(color: AppStyle.blackTextColor),
          textAlign: textAlign,
        ),
        const SizedBox(height: 8,),
        Text(
          value,
          style: style,
          textAlign: textAlign,
        ),
      ],
    );
  }
}
