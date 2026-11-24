
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'firebase_dynamic_link.dart';


class ShareHelper {
  static shareProductLink(String slug) async {
    await Share.share(
      "Welcome to Rana Secret \n press into link to see more details about product from our app".tr+
          "\n${await FirebaseDynamicLink.createProductLink(slug)}\n" +"Or press into link to see it on Rana website".tr+
          '\nhttps://ranasecret.com/product/$slug'

    );
  }
}
