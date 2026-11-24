import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';

class MoreDetailWidget extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const MoreDetailWidget({required this.title,required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
                ),
                Icon(Icons.arrow_forward,color: AppStyle.blackTextColor,)
              ],
            ),
            const SizedBox(height: 10,),
            Divider(
              color: AppStyle.dividerColor.withOpacity(0.7),
            )
          ],
        ),
      ),
    );
  }
}
