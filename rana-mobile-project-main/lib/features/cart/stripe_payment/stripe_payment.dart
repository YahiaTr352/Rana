import 'package:rana/core/controllers/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/index.dart';
import 'package:webview_flutter/webview_flutter.dart';

class StripePayment extends StatelessWidget {
  final bool isFromCart;
  StripePayment({required this.isFromCart});

  @override
  Widget build(BuildContext context) {
    AppController controller = Get.find();
    NavBarController navBarController = Get.find();
    print('url is ${Get.arguments['url']}');
    return WillPopScope(
      onWillPop: () async {
        if(isFromCart){
          Navigator.of(context).popUntil((route) => route.isFirst);
          navBarController.selectedIndex=4;
          Nav.to(Pages.orders);
        } else{
          Get.back();
        }
        return false;
      },
      child: SafeArea(
        child: Scaffold(
          body: WebView(
            initialUrl: Get.arguments['url'],
            javascriptMode: JavascriptMode.unrestricted,
              navigationDelegate: (NavigationRequest request) async{
                if (request.url.startsWith('https://ranasecret.com/api/v2/stripe/cancel')||
                    request.url.startsWith('https://ranasecret.com/api/stripe-payment-success')) {
                  Future.delayed(const Duration(seconds: 5)).then((val) {
                    if(isFromCart){
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      navBarController.selectedIndex=4;
                      Nav.to(Pages.orders);
                    } else{
                      Get.back();
                    }
                  });
                  return NavigationDecision.navigate;
                }
                print('allowing navigation to ${request.url}');
                return NavigationDecision.navigate;
              },
            javascriptChannels: [
              JavascriptChannel(
                  name: 'Print',
                  onMessageReceived: (JavascriptMessage message) {
                    controller.showToast(context, message: message.message);
                  }),
            ].toSet(),
          ),
        ),
      ),
    );
  }
}
