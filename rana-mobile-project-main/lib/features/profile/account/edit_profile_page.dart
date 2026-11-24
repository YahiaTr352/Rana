import 'package:rana/core/constants/enum.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/widgets/app_text_feild.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/core/widgets/country_picker_widget.dart';
import 'package:rana/core/widgets/image.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/features/profile/account/controllers/edit_profile_controller.dart';
import '../../../core/style/style.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage();

  @override
  Widget build(BuildContext context) {
    EditProfileController controller = Get.put(EditProfileController());
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppBarNavBar(
              centerWidget: Text(
                'edit profile'.tr,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
              child: Column(
                children: [

                  Stack(
                    alignment: AlignmentDirectional.bottomStart,
                    children: [
                      Obx(
                         ()=> controller.imagePath.substring(0,5)=='https'?
                          CachedImageWidget(
                            imageUrl: controller.imagePath,
                            width: 120,
                            height: 120,
                            isCircular: true,
                            fit: BoxFit.cover,
                          ):AppImage(
                            path: controller.imagePath,
                            type:  ImageType.File,
                            width: 120,
                            height: 120,
                            boxShape: BoxShape.circle,
                          )
                      ),
                      Positioned(
                        bottom: 10,
                        child: InkWell(
                          onTap: ()async=> controller.showPicker(context),
                          child: CircleAvatar(
                            backgroundColor: AppStyle.primaryColor,
                            radius: 17,
                            child: Icon(Icons.edit,color: AppStyle.whiteColor,size: 20,),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 35,),
                  AppTextField(
                    controller.firstName,
                    label: 'First Name'.tr,
                    type: FieldTypeEnum.LabelTheme,
                  ),
                  const SizedBox(height: 20,),
                  AppTextField(
                    controller.lastName,
                    label: 'Last Name'.tr,
                    type: FieldTypeEnum.LabelTheme,
                  ),
                  const SizedBox(height: 20,),
                  Row(
                    children: [
                      Obx(
                          ()=> CountryPickerWidget(
                            onChanged: (countryCode){
                              print(countryCode.phoneCode);
                              controller.onCountryOnChange(countryCode);
                            },
                            height: 58,
                            selectedCountry: controller.country.value,
                          ),
                      ),
                      const SizedBox(
                        width: 6,
                      ),
                      Expanded(
                        child: AppTextField(
                          controller.phone,
                          label: 'Phone'.tr,
                          keyboardType: TextInputType.phone,
                          type: FieldTypeEnum.LabelTheme,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30,),
                  AppButton(
                    text: "update".tr,
                    withLoading: true,
                    enabled: true,
                    onTap: () async {controller.updateUserData();},
                    margin: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 50,),
                  Obx(()=>AppTextField(
                    controller.password,
                    label: 'Password'.tr,
                    type: FieldTypeEnum.LabelTheme,
                    isSecure: controller.isConfirmPasswordHidden,
                    errorText: controller.passwordError.isNotEmpty?controller.passwordError:null,
                    suffixIcon: IconButton(
                      onPressed: () => controller.isConfirmPasswordHidden =
                      !controller.isConfirmPasswordHidden,
                      icon: controller.isConfirmPasswordHidden
                          ? Assets.icons.eyeWithDiagonalLine.svg()
                          : Icon(
                        Icons.remove_red_eye_outlined,
                        color: AppStyle.lightBlackColor,
                      ),
                    ),
                  )),
                  const SizedBox(height: 25,),
                  Obx(()=>AppTextField(
                    controller.confirmPassword,
                    label: 'Confirm Password'.tr,
                    type: FieldTypeEnum.LabelTheme,
                    isSecure: controller.isPasswordHidden,
                    errorText: controller.confirmPasswordError.isNotEmpty?controller.confirmPasswordError:null,
                    suffixIcon: IconButton(
                      onPressed: () => controller.isPasswordHidden =
                      !controller.isPasswordHidden,
                      icon: controller.isPasswordHidden
                          ? Assets.icons.eyeWithDiagonalLine.svg()
                          : Icon(
                        Icons.remove_red_eye_outlined,
                        color: AppStyle.lightBlackColor,
                      ),
                    ),
                  )),
                  const SizedBox(height: 20,),
                  AppButton(
                    text: "update password".tr,
                    withLoading: true,
                    enabled: true,
                    onTap: () async {controller.resetPassword();},
                    fillColor: AppStyle.blackTextColor,
                    margin: EdgeInsets.zero,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
