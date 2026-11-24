import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/expanded_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductDescriptionWidget extends StatelessWidget {
  final String description;
  const ProductDescriptionWidget({required this.description});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15),
      child: Visibility(
        visible: description.isNotEmpty,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'description'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: AppFontWeight.bold,color: AppStyle.blackTextColor),
            ),
            const SizedBox(height: 4,),
            ExpandedTextWidget(
              text: description,
              textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: AppStyle.boldGreyTextColor,
                  height: 2
              ),
              expandedLength: 500,
            ),
          ],
        ),
      ),
    );
  }
}
