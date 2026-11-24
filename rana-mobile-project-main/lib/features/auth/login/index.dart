import 'package:rana/core/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/widgets/app_title_and_subtitle_widget.dart';
import '../../../core/style/assets.gen.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/validator.dart';
import '../../../core/widgets/button.dart';
import '../../widgets/social_detail.dart';
import 'controller.dart';

class LoginPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    LoginPageController controller = Get.put(LoginPageController());
    return Scaffold(
      key: controller.scaffoldKey,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 30),
        child: Form(
          key: controller.formKey,
          child: Column(
            children: [
              SizedBox(height: Get.height * 0.12),
              AppTitleAndSubTitleWidget(
                title: 'welcome'.tr,
                subtitle: 'Login in to continue'.tr,
              ),
              SizedBox(height: Get.height * .05),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  'Email'.tr,
                  style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                ),
              ),
              SizedBox(height: 6),
              Obx(
                    ()=> TextFormField(
                  controller: controller.email,
                  validator: Validator.notNullValidation,
                  decoration: InputDecoration(
                      hintText: "Your Email".tr,
                      errorText: controller.emailError.isNotEmpty?controller.emailError:null
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  'Password'.tr,
                  style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                ),
              ),
              SizedBox(height: 6),
              Obx(
                    () => TextFormField(
                  controller: controller.password,
                  obscureText: controller.isPasswordHidden,
                  validator: Validator.validatePass,
                  decoration: InputDecoration(
                    hintText: "Password".tr,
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
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap:()async=> Nav.to(Pages.forgetPassword,arguments: [{'email':controller.email.text}]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                      child: Text(
                        "Forget Password?".tr,
                        style: Get.textTheme.labelMedium!.copyWith(color: AppStyle.primaryColor),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: Get.height * .05),
              AppButton(
                text: "Login".tr,
                withLoading: true,
                enabled: true,
                onTap: () async => await controller.login(context),
                margin: EdgeInsets.zero,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: AppStyle.dividerColor.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(width: 6,),
                  Text('or create a new account'.tr , style: Get.textTheme.bodyLarge,),
                  const SizedBox(width: 6,),
                  Expanded(
                    child: Divider(
                      color: AppStyle.dividerColor.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AppButton(
                text: "Sign Up".tr,
                onTap: () async => controller.navToRegister(),
                margin: EdgeInsets.zero,
                enabled: false,
                withLoading: false,
              ),
              const SizedBox(height: 40),
              InkWell(
                onTap: ()=> controller.skip(),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text('Guest Skip'.tr , style: Get.textTheme.bodyMedium!.copyWith(color: AppStyle.primaryColor),),
                ),
              ),
              const SizedBox(height: 20),
              // Text('Login with'.tr , style: Get.textTheme.bodyLarge,),
              // const SizedBox(height: 10),
              // Row(
              //   children: [
              //     Expanded(
              //       child: SocialDetailWidget(
              //         icon: Assets.icons.googleIcon.svg(),
              //         socialName: 'Google'.tr,
              //         onTap: () => null,
              //       ),
              //     ),
              //     const SizedBox(width: 10),
              //     Expanded(
              //       child: SocialDetailWidget(
              //         icon: Assets.icons.facbookSocial.svg(),
              //         socialName: 'Facebook'.tr,
              //         onTap: () => null,
              //       ),
              //     ),
              //   ],
              // ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
