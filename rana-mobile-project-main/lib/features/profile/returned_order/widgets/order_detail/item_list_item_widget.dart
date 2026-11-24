import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/features/product_detail/product_details_page.dart';

import '../../models/returned_order_detail_model.dart';

class ItemListItemWidget extends StatelessWidget {
  final OrderItems itemModel;
  ItemListItemWidget({required this.itemModel});

  @override
  Widget build(BuildContext context) {
    AppController controller = Get.find();
    return InkWell(
      onTap: ()=> Get.to(ProductDetailsPage(tag: itemModel.id.toString()),arguments: {'endPoint':itemModel.productId.toString()}),
      child: IntrinsicHeight(
        child: Row(
          children: [
            CachedImageWidget(
              imageUrl: itemModel.thumbnailImg,
              width: 80,
              height: 110,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 10,),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      itemModel.name,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: AppStyle.blackTextColor,
                        fontWeight: AppFontWeight.medium,
                        height: 1.8,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      controller.getPriceAfterCurrency(itemModel.price),
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          color: AppStyle.primaryColor,
                          fontWeight: AppFontWeight.bold
                      ),
                    ),
                    Text(
                      itemModel.quantity.toString(),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppStyle.lightGreyTextColor
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(start: 20,end: 10),
              child: Text(
                itemModel.quantity.toString(),
                style: Theme.of(context).textTheme.titleLarge!.copyWith(color: AppStyle.primaryColor,),
              ),
            )
          ],
        ),
      ),
    );
  }
}
