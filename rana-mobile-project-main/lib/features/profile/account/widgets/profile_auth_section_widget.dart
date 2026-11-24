import 'package:rana/core/routes.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/dialog_helper.dart';
import 'package:rana/core/widgets/icon_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/account/controllers/profile_controller.dart';

import '../../../../core/style/style.dart';

class ProfileAuthSectionWidget extends StatelessWidget {
  const ProfileAuthSectionWidget();

  @override
  Widget build(BuildContext context) {
    ProfileController controller = Get.find();
    return Container(
      decoration: AppDecorations.shadowDecoration(
        AppStyle.whiteColor,
        AppStyle.greyColor.withOpacity(0.05),
        6,
      ),
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.only(left: 20,right: 20,top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTextButtonWidget(
            text: 'Language'.tr,
            textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
            icon: Assets.icons.setting.svg(),
            space: 15,
            onTap: (){
              DialogHelper.showOptionsDialog(
                  title: "Change Language".tr,
                  description: "Change the app language".tr,
                  moreWidget: ListView.separated(
                    itemCount: controller.languages.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context,index){
                      return InkWell(
                        onTap: ()=> controller.onSelectLanguage(index,context),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 5,horizontal: 10),
                          child: Row(
                            children: [
                              Visibility(
                                visible: controller.chosenLanguage==controller.languages[index],
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 8),
                                  child: Icon(Icons.check,color: AppStyle.primaryColor,size: 15,),
                                ),
                              ),
                              Text(
                                controller.languages[index],
                                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                  color: controller.chosenLanguage==controller.languages[index]?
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
            },
          ),
          Divider(
            color: AppStyle.dividerColor.withOpacity(0.5),
          ),
          IconTextButtonWidget(
            text: 'Currency'.tr,
            textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
            icon: Assets.icons.currency.image(width: 22,height: 22,color: AppStyle.secondaryColor),
            space: 10,
            onTap: (){
              if(!controller.globalController.currenciesLoading&&controller.appController.currencies.isEmpty){
                controller.globalController.getAppCurrencies();
                controller.appController.showToast(context, message: 'Please wait...'.tr);
              }else{
                DialogHelper.showOptionsDialog(
                    title: "Change currency".tr,
                    description: "Change the app currency".tr,
                    moreWidget: ListView.separated(
                      itemCount: controller.appController.currencies.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context,index){
                        return InkWell(
                          onTap: ()=> controller.onSelectCurrency(controller.appController.currencies[index],context),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 5,horizontal: 10),
                            child: Row(
                              children: [
                                Visibility(
                                  visible: controller.appController.selectedCurrency.code==controller.appController.currencies[index].code,
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.only(end: 8),
                                    child: Icon(Icons.check,color: AppStyle.primaryColor,size: 15,),
                                  ),
                                ),
                                Text(
                                  controller.appController.currencies[index].symbol+' (${controller.appController.currencies[index].name})',
                                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                                      color: controller.appController.selectedCurrency.code==controller.appController.currencies[index].code?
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
            },
          ),
          Divider(
            color: AppStyle.dividerColor.withOpacity(0.5),
          ),
          IconTextButtonWidget(
            text: 'Logout'.tr,
            textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
            icon: Assets.icons.logOut.svg(),
            space: 15,
            onTap: (){
              DialogHelper.showDialog(
                  title: "Confirm log out".tr,
                  description: "When you click Confirm Sign Out, you will be logged out of your account".tr,
                  titleActionFirst: 'Confirm'.tr,
                  titleActionSecond: 'Cancel'.tr,
                  onTapActionFirst: ()async{
                    controller.logOut(context);
                  },
                  onTapActionSecond: ()async => Get.back()
              );
            },
          ),
          Divider(
            color: AppStyle.dividerColor.withOpacity(0.5),
          ),
          IconTextButtonWidget(
            text: 'delete my account'.tr,
            textStyle: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
            icon: Assets.icons.deleteIcon.svg(),
            space: 15,
            onTap: (){
              DialogHelper.showDialog(
                  title: "Delete your account".tr,
                  description: "To delete your account, you must enter the password and then confirm the deletion process".tr,
                  titleActionFirst: 'Confirm'.tr,
                  titleActionSecond: 'Cancel'.tr,
                  moreWidget: Obx(
                        ()=> TextFormField(
                      controller: controller.passwordController,
                      validator: Validator.notNullValidation,
                      decoration: InputDecoration(
                          hintText: "Password".tr,
                          errorText: controller.passwordError.isNotEmpty?controller.passwordError:null
                      ),
                    ),
                  ),
                  onTapActionFirst: ()async => controller.deleteUserAccount(context),
                  onTapActionSecond: ()async => Get.back()
              );
            }
          ),
        ],
      ),
    );
  }
}
