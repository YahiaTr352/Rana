import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_title_and_subtitle_widget.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/features/auth/forget_password/controller.dart';
import '../../../core/style/assets.gen.dart';

class ForgetPasswordPage extends StatelessWidget {
  const ForgetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    ForgetPasswordPageController controller =
        Get.put(ForgetPasswordPageController());
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16),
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
              title: 'forget password'.tr,
              subtitle: 'please enter your email we will send a code to it'.tr,
            ),
            SizedBox(height: Get.height * .08),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Obx(()=>TextFormField(
                controller: controller.email,
                decoration: InputDecoration(
                  hintText: "Email".tr,
                  errorText: controller.emailError.isNotEmpty?controller.emailError:null,
                ),
              )),
            ),
            SizedBox(height: Get.height * .07),
            AppButton(text: "Send".tr, onTap: () => controller.forgetPassword()),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "I Remember Password !".tr,
                  style: TextStyle(color: AppStyle.greyTextColor),
                ),
                InkWell(
                  onTap: () => Get.back(),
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
