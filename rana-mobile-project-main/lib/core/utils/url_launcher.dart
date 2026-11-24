import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:url_launcher/url_launcher.dart';



class UrlLauncher{
  static Future<void> openLauncher(String url, BuildContext context) async {
    try{
      await launchUrl(Uri.parse(url));
    }catch(e){
      AppController controller = Get.find();
      controller.showToast(context, message: 'This link is Unavailable');
    }
  }

}