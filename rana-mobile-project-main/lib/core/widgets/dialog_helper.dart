import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import '../style/assets.gen.dart';
import 'button.dart';

class DialogHelper {
  static void showDialog({
    required String title,
    required String titleActionFirst,
    String? titleActionSecond = '',
    Widget? listIcon,
    Widget? moreWidget,
    required String description,
    required Future Function() onTapActionFirst,
    Future Function()? onTapActionSecond,
    bool? secondaryStyleSecondBottom = false ,
  }) {
    Get.dialog(
        Scaffold(
          backgroundColor: Colors.transparent,
          body: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Align(
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.all(10.0),
                margin: EdgeInsets.only(left: 40, right: 40, top: Get.height * 0.1 + 16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppStyle.whiteColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 5 , right: 5),
                          child: GestureDetector(
                            child: Assets.icons.cancelDialog.svg(),
                            onTap: ()=>Get.back(),
                          ),
                        )
                    ),
                    if(listIcon != null) Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 50),
                        child: listIcon
                    ),
                    if(listIcon != null) SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Get.textTheme.titleLarge,
                    ),
                    SizedBox(height: 16),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: Get.textTheme.titleSmall,
                    ),
                    if(moreWidget != null) SizedBox(height: 12),
                    if(moreWidget != null) moreWidget,
                    SizedBox(height: 25),
                    SizedBox(
                      height: 40,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: titleActionSecond!.isEmpty ? 50 : 0),
                        child: Row(
                          children: [
                            titleActionSecond.isEmpty
                                ? SizedBox()
                                : Expanded(
                              child: AppButton(
                                height: 40,
                                withLoading: false,
                                enabled: secondaryStyleSecondBottom!,
                                style: Get.textTheme.bodyMedium!.copyWith(color:secondaryStyleSecondBottom? AppStyle.whiteColor : AppStyle.primaryColor),
                                text: titleActionSecond,
                                onTap: onTapActionSecond!,
                              ),
                            ),
                            Expanded(
                                child: AppButton(
                                  height: 40,
                                  withLoading: false,
                                  style: Get.textTheme.bodyMedium!.copyWith(color: AppStyle.whiteColor),
                                  text: titleActionFirst,
                                  onTap: onTapActionFirst,
                                )),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
        useSafeArea: false
    );
  }

  static void showOptionsDialog({
    required String title,
    required String description,
    Widget? moreWidget,
  }) {
    Get.dialog(
        Scaffold(
          backgroundColor: Colors.transparent,
          body: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Align(
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.all(10.0),
                margin: EdgeInsets.only(left: 40, right: 40, top: Get.height * 0.1 + 16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: AppStyle.whiteColor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 5 , right: 5),
                          child: GestureDetector(
                            child: Assets.icons.cancelDialog.svg(),
                            onTap: ()=>Get.back(),
                          ),
                        )
                    ),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Get.textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: Get.textTheme.titleMedium!.copyWith(color: AppStyle.secondaryColor),
                    ),
                    if(moreWidget != null) SizedBox(height: 12),
                    if(moreWidget != null) moreWidget,
                    SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ),
        ),
        useSafeArea: false
    );
  }


}
