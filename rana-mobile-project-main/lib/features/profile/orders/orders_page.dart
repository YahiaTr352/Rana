import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/pagination/options/list_view.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/orders/controllers/orders_controller.dart';
import 'package:rana/features/profile/orders/models/purchase_model.dart';
import '../../../core/style/style.dart';
import 'shimmer/orders/order_list_item_shimmer.dart';
import 'widgets/orders/order_list_item_widget.dart';


class OrdersPage extends StatelessWidget {
  const OrdersPage();

  @override
  Widget build(BuildContext context) {
    OrdersController controller = Get.put(OrdersController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'my order'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium
              ),
            ),
            trailingIcon: SizedBox(width: 35,height: 35,),
            leadingIcon: Icon(Icons.arrow_back),
            trailingOnTap: () {},
            leadingOnTap: () {Get.back();},
          ),
          const SizedBox(height: 10,),
          Expanded(
            child: ListViewPagination<PurchaseModel>(
              tag: ControllersTags.ordersListTag,
              fetchApi: controller.loadPurchasesData,
              fromJson: (json) => PurchaseModel.fromJson(json),
              initialLoading: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (int i = 0; i < 5; i++) Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8,horizontal: 15),
                    child: OrderListItemShimmer(),
                  )
                ],
              ),
              loading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 15),
                child: OrderListItemShimmer(),
              ),
              padding: EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index, length, purchase) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 8,horizontal: 15),
                  child: ItemAnimation(
                    index: index,
                    elementCount: length,
                    child: OrderListItemWidget(purchaseModel: purchase),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
