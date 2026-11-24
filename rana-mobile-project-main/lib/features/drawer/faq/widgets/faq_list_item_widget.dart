import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';

class FAQListItemWidget extends StatelessWidget {
  final String title;
  final String description;
  FAQListItemWidget({required this.title, required this.description});

  final ValueNotifier<bool> isExpanded = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isExpanded,
      builder: (context,bool expanded,_){
        return Container(
          decoration: AppDecorations.borderedDecoration(0, AppStyle.dividerColor,AppStyle.whiteColor),
          child: Theme(
            data: ThemeData().copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              onExpansionChanged: (value) {
                isExpanded.value = value;
              },
              trailing: const SizedBox(),
              title: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: AppStyle.primaryColor,
                    child: Assets.logoWithoutName.image(color: AppStyle.whiteColor,width: 14,height: 14),
                  ),
                  const SizedBox(width: 10,),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppStyle.blackTextColor, fontWeight: AppFontWeight.medium),
                    ),
                  ),
                ],
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Divider(
                    color: AppStyle.dividerColor,
                  ),
                ),
                Container(
                  color: AppStyle.whiteColor,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Text(
                    description,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(color: AppStyle.blackTextColor),
                  ),
                ),
                const SizedBox(height: 10,),
              ],
            ),
          ),
        );
      },
    );
  }
}
