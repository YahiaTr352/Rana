
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:get/get.dart';
import 'package:rana/features/product_detail/product_details_page.dart';

class FirebaseDynamicLink{
  static const String deepLinkBaseUrl = 'https://ranasecret.page.link';

  static Future<String> createProductLink(String slug) async {
    String link = deepLinkBaseUrl + '?product=$slug';
    DynamicLinkParameters parameters = DynamicLinkParameters(
        link: Uri.parse(link),
        uriPrefix: "https://ranasecret.page.link",
        androidParameters: AndroidParameters(
          packageName: 'com.ranasecret.app',
          minimumVersion: 0
        ),
        iosParameters: IOSParameters(
          bundleId: "com.ranasecret.app",
          appStoreId: '6455497666',
          minimumVersion: "0"
        ),
    );
    final FirebaseDynamicLinks firebaseDynamicLinks = await FirebaseDynamicLinks.instance;
    final refLink = await firebaseDynamicLinks.buildShortLink(
        parameters,
        shortLinkType: ShortDynamicLinkType.unguessable,
    );
    return refLink.shortUrl.toString();
  }

  Future<void> initDynamicLinks() async {
    await 2.seconds.delay();
    final PendingDynamicLinkData? initialLink = await FirebaseDynamicLinks.instance.getInitialLink();
    if (initialLink != null) {
      final Uri deepLink = initialLink.link;
      linkHandler(deepLink);
    }
    FirebaseDynamicLinks.instance.onLink.listen((dynamicLinkData) async {
      final Uri uri = dynamicLinkData.link;
      linkHandler(uri);
    }).onError((error) {
      print(error);
    });
  }

  linkHandler(Uri uri){
    final queryParams = uri.queryParameters;
    if (queryParams.isNotEmpty) {
      if(queryParams.containsKey('product')){
        String slug = queryParams['product']??'IDK';
        Get.to(() => ProductDetailsPage(tag: slug,),arguments: {'endPoint': slug});
      }
    }
  }


}