
import 'package:rana/core/controllers/global_controller.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/widget/side_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/widget/animated_bottom_nav.dart';
import 'controller.dart';

class NavBarPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    NavBarController controller = Get.put(NavBarController());
    return Obx(
      () => WillPopScope(
        onWillPop: () async {
          controller.closeApp(context);
          controller.selectedIndex=0;
      //   Nav.to(Pages.orders);
          return false;
        },
        child: Scaffold(
          key: controller.scaffoldKey,
          resizeToAvoidBottomInset: true,
          body: controller.pages[controller.selectedIndex]!,
          bottomNavigationBar: AnimatedBottomNav(
            currentIndex: controller.selectedIndex,
            onChange: (index) => controller.bottomNavigationOnChange(context,index),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

          drawer: Drawer(
            child: SideMenu(),
          )
        ),
      ),
    );
  }
}
