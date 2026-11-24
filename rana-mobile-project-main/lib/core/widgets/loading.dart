import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/style/assets.gen.dart';
import 'package:blur/blur.dart';

class Loading {
  static overlayLoading() => Get.dialog(
        WillPopScope(
          onWillPop: () async => false,
          child: Stack(
            children: [
              Blur(
                blur: 0.5,
                blurColor: Colors.black,
                child: SizedBox.expand(),
              ),
              LoadingWidget(),
            ],
          ),
        ),
        barrierDismissible: false,
        // useRootNavigator: false,
        barrierColor: Colors.transparent,
      );
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget();
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: Assets.lottie.sparklesLoading2.lottie(),
        ),
        Center(child: Assets.lottie.fashionLoading.lottie()),
      ],
    );
  }
}



