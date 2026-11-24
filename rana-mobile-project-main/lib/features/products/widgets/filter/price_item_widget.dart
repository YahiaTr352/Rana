import 'package:rana/core/constants/enum.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_text_feild.dart';
import 'package:flutter/material.dart';

class PriceItemWidget extends StatelessWidget {
  final String title;
  final TextEditingController controller;
  final Function() onChanged;
  const PriceItemWidget({required this.title,required this.controller,required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              color: AppStyle.blackTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8,),
          Container(
            decoration: AppDecorations.borderedDecoration(0, AppStyle.dividerColor.withOpacity(0.7), AppStyle.whiteColor),
            padding: EdgeInsets.symmetric(horizontal: 20,vertical: 10),
            child: AppTextField(
              controller,
              hint: title,
              type: FieldTypeEnum.BorderLess,
              keyboardType: TextInputType.number,
              onChanged: (input){
                onChanged();
              },
            ),
          )
        ],
      ),
    );
  }
}
