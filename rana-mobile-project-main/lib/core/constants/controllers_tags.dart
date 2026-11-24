abstract class ControllersTags {
  static const String wishListTag = 'wish_list_tag';
  static const String addressListTag = 'address_list_tag';
  static const String cartAddressListTag = 'cart_address_list_tag';
  static const String ordersListTag = 'orders_list_tag';
  static const String returnedOrdersListTag = 'returned_orders_list_tag';
  static const String notificationListTag = 'notification_list_tag';
  static String productsGridTag(String? tag) =>
      tag!=null?'products_grid_tag_$tag':'products_grid_tag';
}
