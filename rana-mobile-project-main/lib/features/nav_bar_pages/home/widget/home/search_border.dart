import 'package:rana/core/constants/enum.dart';
import 'package:rana/core/widgets/app_text_feild.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/style/assets.gen.dart';
import '../../../../../core/style/style.dart';

class searchBorder extends StatelessWidget {
  const searchBorder({
    Key? key,
    required this.onTapNaveSearchPage,
  }) : super(key: key);
  final Function()  onTapNaveSearchPage;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: AppStyle.secondaryColor),
        ),
        child: Row(
          children: [
            Assets.icons.search.svg(),
            SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                TextEditingController(),
                hint: 'Search product'.tr,
                type: FieldTypeEnum.BorderLess,
              ),
            ),
          ],
        ),
      ),
    );
  }
}