import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/pagination/options/list_view.dart';
import 'package:rana/features/cart/widgets/total_price_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/address/models/address_model.dart';
import 'package:rana/features/profile/address/shimmer/address_item_shimmer.dart';
import 'shipment_controller.dart';
import 'widgets/shipment_address_list_item_widget.dart';

class ShipmentPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    ShipmentController controller = Get.put(ShipmentController());
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'Shopping Information'.tr,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: AppStyle.blackTextColor,
                  fontWeight: AppFontWeight.medium
              ),
            ),
            trailingIcon: SizedBox(width: 35,height: 35),
            leadingIcon: Icon(Icons.arrow_back),
            trailingOnTap: () {},
            leadingOnTap: () {Get.back();},
          ),
          const SizedBox(height: 10,),
          Expanded(
            child: ListViewPagination<AddressModel>(
              tag: ControllersTags.cartAddressListTag,
              fetchApi: controller.loadAddressData,
              fromJson: (json) => AddressModel.fromJson(json),
              whenParsing: (address)=> controller.changeSelectedAddress(address),
              initialLoading: ListView(
                children: [
                  for (int i = 0; i < 5; i++) Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8,horizontal: 15),
                    child: AddressItemShimmer(),
                  )
                ],
              ),
              loading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 15),
                child: AddressItemShimmer(),
              ),
              padding: EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index, length, address) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 8,horizontal: 15),
                  child: ItemAnimation(
                    index: index,
                    elementCount: length,
                    child: ShipmentAddressListItemWidget(addressModel: address,index: index,),
                  )),
            ),
          ),
          // Expanded(
          //   child: Obx(() => SingleChildScrollView(
          //     physics: AlwaysScrollableScrollPhysics(),
          //     child: AnimationLimiter(
          //       child: ListView.separated(
          //         physics: NeverScrollableScrollPhysics(),
          //         itemCount: controller.addressLoading ? 4 : controller.address.length,
          //         shrinkWrap: true,
          //         padding: EdgeInsets.only(left: 16, right: 16, bottom: 10, top: 15),
          //         clipBehavior: Clip.none,
          //         itemBuilder: (context, index) {
          //           return ItemAnimation(
          //             index: index,
          //             elementCount: controller.addressLoading ? 4 : controller.address.length,
          //             child: controller.addressLoading
          //                 ? AddressItemShimmer()
          //                 : ShipmentAddressListItemWidget(addressModel: controller.address[index], index: index,),
          //           );
          //         },
          //         separatorBuilder: (context,index){
          //           return const SizedBox(
          //             height: 15,
          //           );
          //         },
          //       ),
          //     ),
          //   )),
          // ),
          const SizedBox(height: 10,),
          AppButton(
            text: 'Add New Address'.tr,
            borderColor: AppStyle.secondaryColor,
            fillColor: AppStyle.whiteBackgroundColor,
            textColor: AppStyle.blackTextColor,
            height: 55,
            withLoading: false,
            onTap: ()async=> controller.navigateToAddAddress(),
            moreWidget: Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: Icon(Icons.add_circle_rounded,color: AppStyle.boldGreyTextColor),
            ),
          ),
          const SizedBox(
            height: 15,
          ),
          Obx(
             ()=> TotalPriceWidget(isLoading: false, price: controller.appController.getPriceAfterCurrency(controller.cartProductsPrice)),
          ),
          AppButton(
            text: 'PROCEED TO PAYMENT'.tr,
            onTap: () async => controller.processToPayment(context),
            margin: EdgeInsets.symmetric(horizontal: 20,vertical: 15),
            enabled: true,
            withLoading: true,
            radius: 0,
          ),
        ],
      ),
    );
  }
}
