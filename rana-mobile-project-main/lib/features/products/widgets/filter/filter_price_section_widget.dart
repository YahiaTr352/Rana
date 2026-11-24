import 'package:rana/core/style/style.dart';
import 'package:rana/features/products/controllers/products_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'price_item_widget.dart';

class FilterPriceSectionWidget extends StatelessWidget {
  final String? id;
  const FilterPriceSectionWidget({required this.id});
  @override
  Widget build(BuildContext context) {
    productsController controller = Get.find(tag: id!=null?id:null);
    return Padding(
      padding: const EdgeInsets.only(left: 15,right: 15,top: 25,bottom: 10),
      child: Row(
        children: [
          PriceItemWidget(
            title: 'from'.tr,
            controller: controller.fromPriceController,
            onChanged: ()=> controller.checkIfFilterAndClearValid(),
          ),
          const SizedBox(width: 10,),
          Text(
            '-',
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              color: AppStyle.blackTextColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 10,),
          PriceItemWidget(
            title: 'to'.tr,
            controller: controller.toPriceController,
            onChanged: ()=> controller.checkIfFilterAndClearValid(),
          ),
        ],
      ),
    );
  }
}
