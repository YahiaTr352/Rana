import 'package:get/get.dart';
import 'package:rana/features/cart/done/order_done_page.dart';
import 'package:rana/features/cart/shipment/shipment_page.dart';
import 'package:rana/features/drawer/coupons/coupons_page.dart';
import 'package:rana/features/drawer/support_card/add_new_ticket_page.dart';
import 'package:rana/features/drawer/support_card/support_card_page.dart';
import 'package:rana/features/nav_bar_pages/nav_bar/controller.dart';
import 'package:rana/features/product_detail/reviews_page.dart';
import 'package:rana/features/profile/returned_order/returned_orders_page.dart';
import 'package:rana/features/profile/setting/setting_page.dart';
import 'package:rana/features/splash_screen/index.dart';

import '../features/cart/cart/cart_page.dart';
import '../features/drawer/faq/faq_pages.dart';
import '../features/drawer/support_card/support_card_details_page.dart';
import 'package:rana/features/nav_bar_pages/brand/brands_page.dart';
import '../features/nav_bar_pages/home/cateogry_page.dart';
import 'package:rana/features/profile/address/address_list_page.dart';
import 'package:rana/features/profile/orders/orders_page.dart';
import '../features/profile/address/add_edit_address_page.dart';
import '../features/profile/account/edit_profile_page.dart';
import '../features/profile/notifications/notification_page.dart';
import '../features/profile/orders/order_detail_page.dart';
import 'package:get/route_manager.dart';

import '../features/auth/code_verification/index.dart';
import '../features/auth/forget_password/index.dart';
import '../features/auth/login/index.dart';
import '../features/auth/reset_password/index.dart';
import '../features/auth/signup/index.dart';
import '../features/nav_bar_pages/nav_bar/index.dart';


abstract class AppRouting {
  static GetPage unknownRoute = GetPage(name: Pages.login.value, page: () => LoginPage());
  static List<GetPage<dynamic>> routes() => [
        //############### AUTH ##################
        GetPage(name: Pages.splash.value, page: () => SplashScreen()),
        GetPage(name: Pages.login.value, page: () => LoginPage()),
        GetPage(name: Pages.signUp.value, page: () => SignUpPage()),
        GetPage(name: Pages.forgetPassword.value, page: () => ForgetPasswordPage( )),
        GetPage(name: Pages.resetPassword.value, page: () => ResetPasswordPage()),
        GetPage(name: Pages.verify.value, page: () => CodeVerificationPage()),
        // //############# NavBar ###################
        GetPage(name: Pages.navBar.value, page: () => NavBarPage(),binding: BindingsBuilder.put(() => NavBarController())),

        // //############# home ###################
        GetPage(name: Pages.categories.value, page: () => CategoryPage()),   
        // GetPage(name: Pages.products.value, page: () => ProductsListPage()),
        // GetPage(name: Pages.setting.value, page: () => SettingPage()),
        GetPage(name: Pages.review.value, page: () => ReviewsPage()),

        // //############# profile ###################
        GetPage(name: Pages.editProfile.value, page: () => EditProfilePage()),
        GetPage(name: Pages.orders.value, page: () => OrdersPage()),
        GetPage(name: Pages.returned_orders.value, page: () => ReturnedOrdersPage()),
        GetPage(name: Pages.orderDetail.value, page: () => OrderDetailPage()),
        GetPage(name: Pages.notifications.value, page: () => NotificationPage()),
        GetPage(name: Pages.favorites.value, page: () => NotificationPage()),
        GetPage(name: Pages.faq.value, page: () => FAQPages()),
        GetPage(name: Pages.support.value, page: () => SupportCardPage()),
        GetPage(name: Pages.supportCardDetail.value, page: () => SupportCardDetailPage()),
        GetPage(name: Pages.address.value, page: () => AddressListPage()),
        GetPage(name: Pages.addAddress.value, page: () => AddEditAddressPage()),
        GetPage(name: Pages.cart.value, page: () => CartPage(),),
        GetPage(name: Pages.brands.value, page: () => BrandsPage()),
        GetPage(name: Pages.coupons.value, page: () => CouponsPage()),
        GetPage(name: Pages.shipment.value, page: () => ShipmentPage()),
        GetPage(name: Pages.paymentDone.value, page: () => OrderOrderPage()),
        GetPage(name: Pages.supportCardTicket.value, page: () => AddNewTicketPage()),
  ];
}

enum Pages {
//====== auth ========
  splash,
  login,
  signUp,
  forgetPassword,
  resetPassword,
  verify,
  home,
  navBar,

//====== home ========
  categories,
  // products,
  // productDetail,
  review,

//====== profile ======== 
  editProfile,
  orders,
  returned_orders,
  orderDetail,
  notifications,
  favorites,
  faq,
  support,
  coupons,
  supportCardDetail,
  address,
  addAddress,
  cart,
  brands,
  shipment,
  paymentDone,
  setting,

  ///add support card
  supportCardTicket,
  ;

  String get value => '/${this.name}';
}

abstract class Nav {
  static Future? to(Pages page, {dynamic arguments,bool preventDuplicates=true}) =>
      Get.toNamed(page.value, arguments: arguments,preventDuplicates: preventDuplicates);

  static Future? replacement(Pages page, {dynamic arguments}) =>
      Get.offNamed(page.value, arguments: arguments);

  static Future? offAll(Pages page, {dynamic arguments}) =>
      Get.offAllNamed(page.value, arguments: arguments);

  static Future? offNamedUntil(Pages page, {dynamic arguments}) =>
      Get.offNamedUntil(page.value, (route) => false, arguments: arguments);

  // static Future? offAllToFirst({dynamic arguments}) =>
  //     Get.offUntil((route) => route.isFirst, arguments: arguments);
}
