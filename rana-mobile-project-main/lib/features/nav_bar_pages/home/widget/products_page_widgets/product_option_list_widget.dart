import 'package:flutter_svg/flutter_svg.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/icon_text_widget.dart';
import 'package:rana/features/products/filter_page.dart';
import '../../../../products/controllers/products_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductOptionListWidget extends StatelessWidget {
  final String? id;
  const ProductOptionListWidget({required this.id});

  @override
  Widget build(BuildContext context) {
    productsController controller = Get.find(tag: id!=null?id:null);
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: ()=> Get.to(FilterPage(id: id)),
                  child: Center(
                    child: Obx(
                        ()=> IconTextButtonWidget(
                          text: 'filters'.tr,
                          textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                              color: controller.isFilterAndClearValid?AppStyle.primaryColor:AppStyle.blackTextColor
                          ),
                          icon: SvgPicture.asset(Assets.icons.arrowIcon.path,color: controller.isFilterAndClearValid?AppStyle.primaryColor:null,),
                          padding: 12,
                        ),
                    )
                  ),
                ),
              ),
              VerticalDivider(
                color: AppStyle.dividerColor.withOpacity(0.5),
                width: 1,
              ),
              Expanded(
                child: InkWell(
                  onTap: ()=> controller.changeProductSorting(),
                  child: Center(
                    child: IconTextButtonWidget(
                      text: 'sort'.tr,
                      textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                      icon: Assets.icons.filterIcon.svg(),
                      padding: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(color: AppStyle.dividerColor.withOpacity(0.5),height: 0,),
      ],
    );
  }
}
