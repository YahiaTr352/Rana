import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_text_feild.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/enum.dart';

class TitleWithTextFieldWidget extends StatelessWidget {
  final String title;
  final Widget? icon;
  const TitleWithTextFieldWidget({required this.title,this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.greyTextColor),
        ),
        const SizedBox(height: 8,),
        Container(
          decoration: AppDecorations.borderedDecoration(0, AppStyle.dividerColor.withOpacity(0.7), AppStyle.whiteColor),
          padding: EdgeInsets.symmetric(horizontal: 20,vertical: 5,),
          // margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom+200),
          child: Row(
            children: [
              Expanded(
                child: AppTextField(
                  TextEditingController(),
                  hint: title,
                  type: FieldTypeEnum.BorderLess,
                  keyboardType: TextInputType.number,
                ),
              ),
              Visibility(
                visible: icon!=null,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: 10,end: 10),
                  child: icon,
                ),
              )
            ],
          ),
        )
      ],
    );
  }
}
