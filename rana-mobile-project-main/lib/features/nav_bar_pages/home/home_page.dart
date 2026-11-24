import 'package:rana/core/widgets/skeleton_widget.dart';
import 'package:rana/features/nav_bar_pages/home/widget/home/home_app_bar_widget.dart';
import '../nav_bar/controller.dart';
import 'controllers/home_controller.dart';
import 'widget/home/carouse_slider.dart';
import 'widget/home/categories_section_widget.dart';
import 'widget/home/featured_products_section.dart';
import 'widget/home/product_section_widget.dart';
import 'widget/home/most_seller_section_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends StatelessWidget {
  HomePage({Key? key}) : super(key: key);

  NavBarController navBarController = Get.find();

  @override
  Widget build(BuildContext context) {
    HomePageController controller = Get.put(HomePageController());
    return RefreshIndicator(
      onRefresh: () async => controller.initialApis(),
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            HomeAppBarWidget(),
            const SizedBox(height: 10,),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Obx(
                       (){
                        if(controller.slidersLoading){
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: SkeletonWidget(
                              width: double.infinity,
                              height: 122,
                              radius: 12,
                            ),
                          );
                        }else{
                          return CarouseSlider(imgList: controller.sliderImages,);
                        }
                      },
                    ),
                    const SizedBox(height: 15),
                    Obx(
                       ()=> CategoriesSectionWidget(isLoading: controller.categoryLoading?true:false,)
                    ),
                    MostSellerWidget(),
                    FeaturedProductsSection(),
                    Obx(
                       () => ProductSectionWidget(isLoading: controller.productsLoading? true: false,)
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
