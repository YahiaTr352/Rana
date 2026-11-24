import 'package:rana/core/constants/defaults.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/dialog_helper.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/widget/side_menu_item.dart';
import 'package:rana/features/products/products_list_page.dart';
import '../../../profile/notifications/notification_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/controllers/app_controller.dart';
import '../../../../core/widgets/image.dart';

class SideMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    AppController appController = Get.find();
    NavBarController navBarController = Get.find();
    return ListView(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15,vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              navBarController.isUserGuest()?AppImage(
                height: 60,
                width: 60,
                borderRadius: BorderRadius.circular(100),
                type: ImageType.CachedNetwork,
                path: Default.anonymousUserImage
              ): Obx(
                  ()=> AppImage(
                    height: 60,
                    width: 60,
                    borderRadius: BorderRadius.circular(100),
                    type: ImageType.CachedNetwork,
                    path: appController.user.avatarOriginal.value,
                  ),
              ),
              SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  navBarController.isUserGuest()?Text(
                    "Guest User".tr,
                    style: Get.textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),):
                  Obx(()=> Text(
                    appController.user.name.value,
                    style: Get.textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),),),
                  SizedBox(height: 8),
                  Text(navBarController.isUserGuest()?'':appController.user.email,style: Get.textTheme.bodyMedium!.copyWith(color: AppStyle.boldGreyTextColor.withOpacity(0.5))),
                ],
              )
             ],
          ),
        ),
        const SizedBox(height: 10,),
        Container(
          height: 20,
          color: AppStyle.spacesColor,
        ),
        const SizedBox(height: 10,),
        SideMenuItem(
          itemName: 'Home'.tr,
          onTap: () {
            navBarController.closeDrawer();
            navBarController.selectedIndex=0;
          },
          icon: Assets.icons.homeDrawer.path,
        ),
        SideMenuItem(
          itemName: 'All Products'.tr,
          onTap: () {
            navBarController.closeDrawer();
            Get.to(ProductsListPage(
              id: null,
              type: 'all',
            ),arguments: [{'type': 'all'}],preventDuplicates: false);
          },
          icon: Assets.icons.newProducts.path,
        ),
        SideMenuItem(
          itemName: 'Brands'.tr,
          onTap: () {
            navBarController.closeDrawer();
            Nav.to(Pages.brands);
          },
          icon: Assets.icons.brands.path,
        ),
        SideMenuItem(
          itemName: 'Notifications'.tr,
          onTap: () {
            if(navBarController.isUserGuest()){
              appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
            }else{
              navBarController.closeDrawer();
              Get.to(NotificationPage());
            }
          },
          icon: Assets.icons.notificatiionDrawer.path,
        ),
        SideMenuItem(
          itemName: 'Language'.tr,
          onTap: () {
            DialogHelper.showOptionsDialog(
                title: "Change Language".tr,
                description: "Change the app language".tr,
                moreWidget: ListView.separated(
                  itemCount: navBarController.languages.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context,index){
                    return InkWell(
                      onTap: ()=> navBarController.onSelectLanguage(index,context),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 5,horizontal: 10),
                        child: Row(
                          children: [
                            Visibility(
                              visible: navBarController.chosenLanguage==navBarController.languages[index],
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(end: 8),
                                child: Icon(Icons.check,color: AppStyle.primaryColor,size: 15,),
                              ),
                            ),
                            Text(
                              navBarController.languages[index],
                              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                  color: navBarController.chosenLanguage==navBarController.languages[index]?
                                  AppStyle.primaryColor:
                                  AppStyle.lightBlackColor
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (context,index){
                    return SizedBox(height: 4,);
                  },
                )
            );
            navBarController.closeDrawer();
          },
          icon: Assets.icons.setting.path,
        ),
        SideMenuItem(
          itemName: 'Currency'.tr,
          onTap: () {
            if(!navBarController.globalController.currenciesLoading&&navBarController.appController.currencies.isEmpty){
              navBarController.globalController.getAppCurrencies();
              navBarController.appController.showToast(context, message: 'Please wait...'.tr);
            }else{
              DialogHelper.showOptionsDialog(
                  title: "Change currency".tr,
                  description: "Change the app currency".tr,
                  moreWidget: ListView.separated(
                    itemCount: navBarController.appController.currencies.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context,index){
                      return InkWell(
                        onTap: ()=> navBarController.onSelectCurrency(navBarController.appController.currencies[index],context),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 5,horizontal: 10),
                          child: Row(
                            children: [
                              Visibility(
                                visible: navBarController.appController.selectedCurrency.code==navBarController.appController.currencies[index].code,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 8),
                                  child: Icon(Icons.check,color: AppStyle.primaryColor,size: 15,),
                                ),
                              ),
                              Text(
                                navBarController.appController.currencies[index].symbol+' (${navBarController.appController.currencies[index].name})',
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                    color: navBarController.appController.selectedCurrency.code==navBarController.appController.currencies[index].code?
                                    AppStyle.primaryColor:
                                    AppStyle.lightBlackColor
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (context,index){
                      return SizedBox(height: 4,);
                    },
                  )
              );
            }
            navBarController.closeDrawer();
          },
          icon: Assets.icons.currency.path,
          isSvg: false,
        ),
        SideMenuItem(
          itemName: 'All Coupons'.tr,
          onTap: () {
            if(navBarController.isUserGuest()){
              appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
            }else{
              navBarController.closeDrawer();
              Nav.to(Pages.coupons);
            }
          },
          icon: Assets.icons.couponIcon.path,
          isSvg: false,
        ),
        SideMenuItem(
          itemName: 'support'.tr,
          onTap: () {
            if(navBarController.isUserGuest()){
              appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
            }else{
              navBarController.closeDrawer();
              Nav.to(Pages.support);
            }
          },
          icon: Assets.icons.supportIcon.path,
        ),
        SideMenuItem(
          itemName: 'common question'.tr,
          onTap: () {
            if(navBarController.isUserGuest()){
              appController.showToast(context, message: 'Please Login First'.tr,status: ToastStatus.warning);
            }else{
              navBarController.closeDrawer();
              Nav.to(Pages.faq);
            }
          },
          icon: Assets.icons.faqIcon.path,
        ),
        SizedBox(height: 10,),
        Container(
          height: 20,
          color: AppStyle.spacesColor,
        ),
        SizedBox(height: 10,),
        SideMenuItem(
          itemName: navBarController.isUserGuest()?'Login'.tr:'Logout'.tr,
          onTap: () => navBarController.isUserGuest()?Nav.offAll(Pages.login):DialogHelper.showDialog(
              title: "Confirm log out".tr,
              description: "When you click Confirm Sign Out, you will be logged out of your account".tr,
              titleActionFirst: 'Confirm'.tr,
              titleActionSecond: 'Cancel'.tr,
              onTapActionFirst: ()async{
                Get.back();
                navBarController.logOut(context);
              },
              onTapActionSecond: ()async => Get.back()
          ),
          icon: Assets.icons.logOut.path,
        ),

      ],
    );
  }
}
