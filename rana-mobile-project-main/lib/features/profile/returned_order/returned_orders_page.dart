import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/pagination/options/list_view.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/orders/shimmer/orders/order_list_item_shimmer.dart';
import 'package:rana/features/profile/returned_order/controller/returned_orders_controller.dart';
import 'package:rana/features/profile/returned_order/models/returned_order_model.dart';
import '../../../core/style/style.dart';
import 'widgets/returned_order_list_item_widget.dart';


class ReturnedOrdersPage extends StatelessWidget {
  const ReturnedOrdersPage();

  @override
  Widget build(BuildContext context) {
    ReturnedOrdersController controller = Get.put(ReturnedOrdersController());
    return Scaffold(
      body: Column(
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'returned order'.tr,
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
            child: ListViewPagination<ReturnedOrderModel>(
              tag: ControllersTags.returnedOrdersListTag,
              fetchApi: controller.loadPurchasesData,
              fromJson: (json) => ReturnedOrderModel.fromJson(json),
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
                    child: ReturnedOrderListItemWidget(returnedOrderModel: purchase),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
