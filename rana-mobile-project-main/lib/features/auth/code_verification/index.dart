import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/app_title_and_subtitle_widget.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/features/auth/code_verification/controller.dart';
import 'package:pinput/pinput.dart';
import '../../../core/constants/enum.dart';
import '../../../core/style/assets.gen.dart';

class CodeVerificationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    CodeVerificationPageController controller = Get.put(CodeVerificationPageController());
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Form(
          key: controller.formKey,
          child: Column(
            children: [
              SizedBox(height: 40),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: IconButton(
                  icon: controller.appController.isEnglish
                      ? Assets.icons.arrowLeft.svg()
                      : Assets.icons.arrowRight.svg(),
                  onPressed: () => Get.back(),
                ),
              ),
              SizedBox(height: Get.height * 0.05),
              AppTitleAndSubTitleWidget(
                title: 'verify account'.tr,
                subtitle: "We’ve sent the code to the email".tr + '${controller.email}',
              ),
              const SizedBox(height: 20),
              SizedBox(height: Get.height * .08),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Pinput(
                  controller: controller.pinCode,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  length: 6,
                  validator: (input)=> Validator.verifyCodeValidation(input!),
                  errorTextStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppStyle.redColor),
                  submittedPinTheme: PinTheme(
                    height: 60,
                    width: 60,
                    textStyle: Get.textTheme.titleLarge,
                    decoration: BoxDecoration(
                      color: AppStyle.whiteColor,
                      border: Border.all(color: AppStyle.primaryColor),
                    ),
                  ),
                  defaultPinTheme: PinTheme(
                    height: 60,
                    width: 60,
                    textStyle: Get.textTheme.titleLarge,
                    decoration: BoxDecoration(
                      color: AppStyle.whiteColor,
                      border: Border.all(color: AppStyle.blackTextColor),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Obx(
                  () => controller.time.isEmpty
                      ? Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                "don`t get a code?".tr,
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            InkWell(
                              onTap: controller.time.isEmpty
                                  ? () => controller.resendCode(context)
                                  : null,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(
                                  'click to resend'.tr,
                                  style: controller.time.isEmpty
                                      ? TextStyle(
                                          fontWeight: AppFontWeight.bold,
                                          fontSize: 12)
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Text('Resend : '.tr+controller.time,
                          textAlign: TextAlign.center,
                          style: Get.textTheme.bodyLarge!
                              .copyWith(color: AppStyle.primaryColor)),
                ),
              ),
              SizedBox(height: 40),
              AppButton(
                text: "verify".tr,
                onTap: () => controller.verifyCode(context),
                withLoading: controller.verifyType==VerifyType.LoginVerify||controller.verifyType==VerifyType.SignUp?true:false,
              ),
              const SizedBox(height: 16),
              controller.verifyType == VerifyType.ForgetPassword
                  ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "I Remember Password !".tr,
                    style: TextStyle(color: AppStyle.greyTextColor),
                  ),
                  InkWell(
                    onTap: () => controller.navigateToLogin(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        "Login".tr,
                        style: TextStyle(color: AppStyle.blackTextColor),
                      ),
                    ),
                  )
                ],
              )
                  : SizedBox(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
