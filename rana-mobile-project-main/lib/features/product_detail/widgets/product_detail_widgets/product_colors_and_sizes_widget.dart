import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/product_detail/controllers/product_controller.dart';


class ProductColorsAndSizesWidget extends StatelessWidget {
  final String tag;
  const ProductColorsAndSizesWidget({required this.tag});

  Widget getColorWidget(String color,bool isSelected) {
    return CircleAvatar(
      radius: 15,
      backgroundColor: isSelected ? AppStyle.primaryColor :Colors.transparent,
      child: CircleAvatar(
        radius: 13,
        backgroundColor: Color(int.parse(color.substring(1, 7), radix: 16) + 0xFF000000),
      ),
    );
  }

  Widget getSizeWidget(String size,bool isSelected) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10,vertical: 5),
      decoration: AppDecorations.borderedDecoration(0, isSelected? AppStyle.primaryColor : Colors.transparent,  AppStyle.whiteBackgroundColor),
      child: Text(
        size,
        style: Get.theme.textTheme.titleSmall!.copyWith(color: AppStyle.blackTextColor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ProductController controller = Get.find(tag: tag);
    return SizedBox(
      width: Get.width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Visibility(
              visible: controller.detail.colors.isNotEmpty,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'colors'.tr,
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: AppFontWeight.bold,
                        color: AppStyle.blackTextColor),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  SizedBox(
                    height: 30,
                    child: ListView.separated(
                      itemBuilder: (context, index) {
                        return Obx(
                            ()=> InkWell(
                              onTap: ()=> controller.changeSelectedColor(controller.detail.colors[index].name),
                              child: getColorWidget(controller.detail.colors[index].color,controller.selectedColor==controller.detail.colors[index].name),
                            )
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const SizedBox(width: 6,);
                      },
                      itemCount: controller.detail.colors.isNotEmpty?controller.detail.colors.length:0,
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                ],
              ),
            ),
            Visibility(
              visible: controller.detail.options.isNotEmpty,
              child: ListView.separated(
                itemCount: controller.detail.options.length,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemBuilder: (context,index){
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.detail.options[index].title,
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                            fontWeight: AppFontWeight.bold,
                            color: AppStyle.blackTextColor),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          itemBuilder: (context, indx) {
                            return Obx(
                                ()=> InkWell(
                                  onTap: ()=> controller.changeSelectedOption(index,controller.detail.options[index].options[indx]),
                                  child: getSizeWidget(controller.detail.options[index].options[indx],controller.selectedOptions[index]==controller.detail.options[index].options[indx]),
                                )
                            );
                          },
                          separatorBuilder: (context, index) {
                            return const SizedBox(width: 6,);
                          },
                          itemCount: controller.detail.options.isNotEmpty?controller.detail.options[index].options.length:0,
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                        ),
                      ),
                    ],
                  );
                },
                separatorBuilder: (context,index){
                  return const SizedBox(height: 20,);
                },
              )
            )
          ],
        ),
      ),
    );
  }
}
