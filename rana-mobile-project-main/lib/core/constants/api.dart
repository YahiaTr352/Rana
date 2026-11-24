import 'package:flutter/foundation.dart' show kDebugMode;

abstract class API {
  //##########  Base Url  ##########
  static const bool _useLocalApi =
      kDebugMode && bool.fromEnvironment('RANA_LOCAL_API');
  static const String baseUrl = _useLocalApi
      ? 'http://127.0.0.1:8000/api/v2/'
      : 'https://ranasecret.com/api/v2/';

  //
  static const String something = '';
  static String someThing(int id) => '$id';

  //########### AUTH ###############
  static const String signIn = 'auth/login';
  static const String signInConfirmCode = 'auth/confirm_code';
  static const String signInResendCode = 'auth/resend_code';
  static const String signUp = 'auth/signup';
  static const String forgetPasswordRequest = 'auth/password/forget_request';
  static const String forgetPasswordResendCode = 'auth/password/resend_code';
  static const String resendCode = 'auth/code/resend';
  static const String verified = 'auth/code/verified';
  static const String resetPassword = 'auth/password/confirm_reset';
  static const String logout = 'auth/logout';
  static const String deleteAccount = 'auth/delete-account';
  static const String changeLanguage = 'change-mobile-language';

  //########### Home ###############
  static const String categoryHome = 'categories/home';
  static const String productNewArriveHome = 'products/new-arrived';
  static const String sliderImages = 'sliders';
  // static const String bestSellerProducts = 'most-purchased-products';
  static const String bestSellerProducts = 'products/best-seller';
  static const String featureProducts = 'products/featured';


  //########### Category ###############
  static const String categoryApi = 'categories';
  static const String subCategoryApi = 'sub-categories/';

  //########### Product Detail ###############
  static const String productDetail = 'products/';
  static const String relatedProduct = 'products/related/';
  static const String productListReviews = 'reviews/product/';
  static const String reviewsInfo = 'product/rate/';
  static const String addReview = 'reviews/submit';

  //########### Flash Deal ###############
  static const String flashDeals = 'flash-deals';

  //########### brand ###############
  static const String brands = 'brands';

  //########### notification ###############
  static const String getNotifications = 'firebase-notifications';

  //########### Product Api ###############
  static const String allProduct = 'products';
  static const String filterProductList = 'filter-products';

  //########### wishList ###############
  static const String getWishList = 'wishlists';
  static const String wishListCheckProduct = 'wishlists-check-product';
  static const String addProductToWishList = 'wishlists-add-product';
  static const String removeProductToWishList = 'wishlists-remove-product';

  //########### address ###############
  static const String getAddress = 'user/shipping/address';
  static const String getCountries = 'countries';
  static const String getStatesByCountry = 'states-by-country/';
  static const String getCitiesByState = 'cities-by-state/';
  static const String deleteAddress = 'user/shipping/delete/';
  static const String addAddress = 'user/shipping/create';
  static const String editAddress = 'user/shipping/update';
  static const String makeAddressDefault = 'user/shipping/make_default';

  //########### orders ###############
  static const String getOrdersList = 'purchase-history';
  static const String getOrderDetails = 'purchase-history-details/';
  static const String getOrderItems = 'purchase-history-items/';
  static const String reOrderApi = 're-order';
  static const String returnOrderApi = 'order_return';
  static String returnOrderDetailApi(String id) => 'order_return/$id';
  static const String rePayApi = 're-pay-order';

  //########### Profile ###############
  static const String profileCounters = 'profile/counters';
  static const String profileUpdateImage = 'profile/update-image';
  static const String profileUpdateData = 'profile/update';
  static const String currenciesData = 'currencies';

  //########### Cart ###############
  static const String cartApi = 'carts';
  static const String cartSummeryApi = 'cart-summary';
  static const String addToCartApi = 'carts/add';
  static const String changeCartItemQuantityApi = 'carts/change-quantity';
  static const String storeShippingInfoApi = 'store-shipping-info';
  static const String getTimeForDayApi = 'get-time-for-day';
  static const String storeDeliveryInfoApi = 'store-delivery-info';
  static const String paymentApi = 'payment';
  static const String shipmentTypesApi = 'get-shipping-types';
  static const String couponApplyApi = 'coupon-apply';

  //########### Star ###############
  static const String getStar = 'celebrities';
  static const String starDetail = 'celebrities/';

  //########### Drawer ###############
  static const String getCoupons = 'coupons';
  static const String getQA = 'get-faqs';
  static const String getSupportCardTickets = 'tickets';
  static const String getSupportCardReplays = 'tickets/';
  static const String addNewTicket = 'tickets';
  static const String addNewReplay = 'tickets/reply';
}
