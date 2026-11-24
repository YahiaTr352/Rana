import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/pagination/options/list_view.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/shimmer/product_detail/product_list_item_shimmer.dart';
import 'package:rana/features/profile/wishlist/wishlist_controller.dart';
import 'models/wish_product_model.dart';
import 'widgets/wish_product_list_item_widget.dart';

class WishListPage extends StatelessWidget {
  const WishListPage();

  @override
  Widget build(BuildContext context) {
    NavBarController navBarController = Get.find();
    WishListController controller = Get.put(WishListController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'favorite'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium),
            ),
            leadingIcon: const SizedBox(
              width: 35,
              height: 35,
            ),
            trailingIcon: const SizedBox(
              width: 35,
              height: 35,
            ),
            leadingOnTap: () {},
            trailingOnTap: () {},
          ),
          const SizedBox(
            height: 10,
          ),
          Expanded(
            child: ListViewPagination<WishProductModel>(
              tag: ControllersTags.wishListTag,
              fetchApi: controller.loadWishListData,
              fromJson: (json) => WishProductModel.fromJson(json),
              initialLoading: ListView(
                children: [
                  for (int i = 0; i < 5; i++) Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8,horizontal: 15),
                    child: ProductListItemShimmer(),
                  )
                ],
              ),
              loading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 15),
                child: ProductListItemShimmer(),
              ),
              padding: EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index, length, wishList) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 8,horizontal: 15),
                  child: ItemAnimation(
                    index: index,
                    elementCount: length,
                    child: WishProductListItemWidget(
                      productModel: wishList,
                      index: index,
                    ),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
