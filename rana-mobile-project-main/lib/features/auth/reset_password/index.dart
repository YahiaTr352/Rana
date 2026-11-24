import 'package:rana/core/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_title_and_subtitle_widget.dart';
import 'package:rana/core/widgets/button.dart';
import 'controller.dart';

class ResetPasswordPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    ReSetPasswordController controller = Get.put(ReSetPasswordController());
    return Scaffold(
      body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 25),
          child: Column(
          children: [
            SizedBox(height: 40),
            Align(
              alignment: AlignmentDirectional.topStart,
              child: IconButton(
                icon:controller.appController.isEnglish
                    ? Assets.icons.arrowLeft.svg()
                    : Assets.icons.arrowRight.svg(),
                onPressed: () => Get.back(),
              ),
            ),
            SizedBox(height: Get.height * 0.05),
            AppTitleAndSubTitleWidget(
              title: 'reset password'.tr,
              subtitle: 'please enter new password'.tr,
            ),
            SizedBox(height: 60),
            Align(
              alignment: AlignmentDirectional.topStart,
              child: Text(
                'New Password'.tr,
                style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
              ),
            ),
            SizedBox(height: 6),
            Obx(
                  () => TextFormField(
                controller: controller.password,
                obscureText: controller.isPasswordHidden,
                decoration: InputDecoration(
                  hintText: "New Password".tr,
                  errorText: controller.passwordError.isNotEmpty?controller.passwordError:null,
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
                ),
              ),
            ),
            const SizedBox(height: 25),
            Align(
              alignment: AlignmentDirectional.topStart,
              child: Text(
                'Confirm Password'.tr,
                style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
              ),
            ),
            SizedBox(height: 6),
            Obx(
                  () => TextFormField(
                controller: controller.confirmPassword,
                obscureText: controller.isConfirmPasswordHidden,
                decoration: InputDecoration(
                  hintText: "Confirm Password".tr,
                  errorText: controller.confirmPasswordError.isNotEmpty?controller.confirmPasswordError:null,
                  suffixIcon: IconButton(
                    onPressed: () => controller.isConfirmPasswordHidden = !controller.isConfirmPasswordHidden,
                    icon: controller.isConfirmPasswordHidden
                        ? Assets.icons.eyeWithDiagonalLine.svg()
                        : Icon(
                      Icons.remove_red_eye_outlined,
                      color: AppStyle.lightBlackColor,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: Get.height * .07),
            AppButton(
                text: "Confirm".tr,
                margin: EdgeInsets.zero,
                onTap: () async => controller.resetPassword(context)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "I Remember Password !".tr,
                  style: TextStyle(color: AppStyle.greyTextColor),
                ),
                InkWell(
                  onTap: () => Nav.offAll(Pages.login),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      "Login".tr,
                      style: TextStyle(color: AppStyle.blackTextColor),
                    ),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
