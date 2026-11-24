import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/features/product_detail/product_details_page.dart';
import 'package:rana/features/profile/orders/models/purchase_item_model.dart';
import 'package:flutter/material.dart';


class OrderDetailItemWidget extends StatelessWidget {
  final PurchaseItemModel itemModel;
  OrderDetailItemWidget({required this.itemModel});

  @override
  Widget build(BuildContext context) {
    AppController controller = Get.find();
    return InkWell(
      onTap: ()=> Get.to(ProductDetailsPage(tag: itemModel.productId.toString()),arguments: {'endPoint':itemModel.productId.toString()}),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
        child: IntrinsicHeight(
          child: Row(
            children: [
              CachedImageWidget(
                imageUrl: itemModel.image,
                width: 100,
                height: Get.height*0.2,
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
                        itemModel.category,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: AppStyle.lightGreyTextColor
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        itemModel.productName,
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
      ),
    );
  }
}
