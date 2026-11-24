import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/product_details_page.dart';
import 'package:rana/features/profile/wishlist/models/wish_product_model.dart';
import 'package:rana/features/profile/wishlist/wishlist_controller.dart';

class WishProductListItemWidget extends StatelessWidget {
  final WishProductModel productModel;
  final int index;
  const WishProductListItemWidget({required this.productModel,required this.index});

  @override
  Widget build(BuildContext context) {
    WishListController controller = Get.find();
    return InkWell(
      onTap: ()=> Get.to(ProductDetailsPage(tag: productModel.productId.toString()),arguments: {'endPoint':productModel.productId.toString()}),
      child: Container(
        decoration: AppDecorations.borderedDecoration(0,AppStyle.secondaryColor,Colors.transparent,borderWidth: 0.5),
        height: 120,
        child: IntrinsicHeight(
          child: Row(
            children: [
              CachedImageWidget(
                imageUrl: productModel.thumbnailImage,
                width: 100,
                height: Get.height*0.27,
                fit: BoxFit.cover,
              ),
              VerticalDivider(
                width: 0,
                color: AppStyle.dividerColor.withOpacity(0.5),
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
                        productModel.category??'',
                        style: Theme.of(context).textTheme.labelMedium!.copyWith(color: AppStyle.lightGreyTextColor),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5,),
                      Text(
                        productModel.name??'',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppStyle.blackTextColor,fontWeight: AppFontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5,),
                      Text(
                        controller.appController.getPriceAfterCurrency(productModel.basePrice),
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                            color: AppStyle.primaryColor,
                            fontWeight: AppFontWeight.bold
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Obx(
                  ()=> InkWell(
                    onTap: productModel.fav?(){
                      productModel.favOnTap();
                      controller.removeProductFromWishList(index: index, id: productModel.productId);
                    }:null,
                    child: Padding(
                        padding: EdgeInsetsDirectional.only(start: 20,end: 10,top: 8,bottom: 8),
                        child: productModel.fav?
                        Assets.icons.loveIcon.svg(color: AppStyle.primaryColor,width: 22,height: 22):
                        Assets.icons.loveOutlineIcon.svg(color: AppStyle.primaryColor,width: 22,height: 22)
                    ),
                  ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
