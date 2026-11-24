import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/widgets/app_title_and_subtitle_widget.dart';
import '../../../core/style/assets.gen.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/validator.dart';
import '../../../core/widgets/button.dart';
import 'controller.dart';
import 'widgets/accept_terms_and_conditions_widget.dart';

class SignUpPage extends StatelessWidget {

  const SignUpPage({super.key });
  @override
  Widget build(BuildContext context) {
    SignUpPageController controller = Get.put(SignUpPageController());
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
                title: 'hello'.tr,
                subtitle: 'create an account'.tr,
              ),
              SizedBox(height: Get.height * .05),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  'First Name'.tr,
                  style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                ),
              ),
              SizedBox(height: 6),
              Obx(
                ()=> TextFormField(
                  controller: controller.firstName,
                  validator: Validator.notNullValidation,
                  decoration: InputDecoration(
                      hintText: "First Name".tr,
                      errorText: controller.firstNameError.isNotEmpty?controller.firstNameError:null
                  ),

                ),
              ),
              const SizedBox(height: 18),

              Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  'Last Name'.tr,
                  style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                ),
              ),
              SizedBox(height: 6),
              Obx(
                    ()=> TextFormField(
                  controller: controller.lastName,
                  validator: Validator.notNullValidation,
                  decoration: InputDecoration(
                      hintText: "Last Name".tr,
                      errorText: controller.lastNameError.isNotEmpty?controller.lastNameError:null
                  ),
                ),
              ),
              const SizedBox(height: 18),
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
                  validator: Validator.emailValidation,
                  decoration: InputDecoration(
                      hintText: "Email".tr,
                      errorText: controller.emailError.isNotEmpty? controller.emailError:null
                  ),
                ),
              ),
              const SizedBox(height: 18),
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
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  'Retype Password'.tr,
                  style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                ),
              ),
              SizedBox(height: 6),
              Obx(
                    () => TextFormField(
                  controller: controller.passwordConfirm,
                  obscureText: controller.isConfirmPasswordHidden,
                  validator: (input){
                    if(input==null||input.isEmpty){
                      return Validator.notNullValidation(input);
                    }
                    return Validator.passwordAndConfirmEqual(controller.password.text, input);
                  },
                  decoration: InputDecoration(
                    hintText: "Retype Password".tr,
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
              SizedBox(height: 20),
              AcceptTermsAndConditionsWidget(
                onAccept: (value) {
                  controller.acceptTermsAndConditions = value;
                },
              ),
              SizedBox(height: Get.height * .04),
              AppButton(
                text: "Sign Up".tr,
                withLoading: true,
                enabled: true,
                onTap: () async => controller.signUp(context),
                margin: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),
              Text('Already have an account?'.tr , style: Get.textTheme.bodyMedium,),
              const SizedBox(height: 12),
              AppButton(
                text: "Login".tr,
                onTap: () async => Get.back(),
                margin: EdgeInsets.zero,
                enabled: false,
                withLoading: false,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
