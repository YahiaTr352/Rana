
import 'package:flutter/cupertino.dart';
import 'package:rana/core/style/style.dart';
import 'package:flutter/material.dart';

class PriceDiscountWidget extends StatelessWidget {
  final String price;
  final String? discount;
  final bool isBold;
  final bool? hasDiscount;
  const PriceDiscountWidget({required this.price,this.discount,this.isBold=false, this.hasDiscount});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          price,
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: AppStyle.primaryColor,
              fontWeight: isBold?AppFontWeight.bold:AppFontWeight.regular
          ),
        ),
        Visibility(
          visible: discount!=null&&hasDiscount==true,
          child: Text(
            ' - ',
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: AppStyle.primaryColor,
                fontWeight: isBold?AppFontWeight.bold:AppFontWeight.regular
            ),
          ),
        ),
        Visibility(
          visible: discount!=null&&hasDiscount==true,
          child: Text(
            discount??'',
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: AppStyle.primaryColor,
                decoration: TextDecoration.lineThrough,
                decorationColor: AppStyle.primaryColor,
                fontWeight: isBold?AppFontWeight.bold:AppFontWeight.regular
            ),
          ),
        ),
      ],
    );
  }
}
