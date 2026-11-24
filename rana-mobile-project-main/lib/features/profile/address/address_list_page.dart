import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/controllers_tags.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_animation/item_animation.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/pagination/options/list_view.dart';
import 'package:rana/features/profile/address/controllers/address_controller.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:rana/features/profile/address/shimmer/address_item_shimmer.dart';
import 'package:rana/features/profile/address/widgets/address_list/address_list_item_widget.dart';
import 'models/address_model.dart';

class AddressListPage extends StatelessWidget {
  const AddressListPage();

  @override
  Widget build(BuildContext context) {
    AddressController controller = Get.put(AddressController());
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AppBarNavBar(
            centerWidget: Text(
              'my address'.tr,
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
          const SizedBox(height: 15,),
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
          const SizedBox(height: 15,),
          Expanded(
            child: ListViewPagination<AddressModel>(
              tag: ControllersTags.addressListTag,
              fetchApi: controller.loadAddressData,
              whenParsing: (address)=> controller.changeSelectedAddress(address),
              fromJson: (json) => AddressModel.fromJson(json),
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
                    child: addressListItemWidget(addressModel: address,index: index,),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
