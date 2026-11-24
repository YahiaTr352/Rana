import 'package:rana/core/style/style.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:get/get.dart';


class CarouseSlider extends StatelessWidget {
  final List<String> imgList;
  CarouseSlider({required this.imgList});

  RxInt activeIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
              height: 122,
              viewportFraction: 0.9,
              autoPlay: true,
              enlargeCenterPage: true,
              onPageChanged: (index, reason) {
                activeIndex.value = index;
              }),
          items: imageSliders,
        ),
        SizedBox(height: 5  ),
        Obx(() => AnimatedSmoothIndicator(
              activeIndex: activeIndex.value,
              count: imgList.length,
              effect: ExpandingDotsEffect(
                dotHeight: 6,
                dotWidth: 6,
                activeDotColor: AppStyle.primaryColor,
              ),
            ))
      ],
    );
  }

  late final List<Widget> imageSliders = imgList
      .map((item) => CachedImageWidget(
        imageUrl: item,
        width: Get.width,
        height: 122,
        radius: 0,
        fit: BoxFit.cover,
      ))
      .toList();
}
