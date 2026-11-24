import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';

class FilterTitleWidget extends StatelessWidget {
  final String title;
  const FilterTitleWidget({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppStyle.whiteBackgroundColor,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
      ),
    );
  }
}
