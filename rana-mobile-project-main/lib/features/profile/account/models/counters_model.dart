import 'package:get/get.dart';

class CountersModel {
  RxInt _cartItemCount = RxInt(0);
  get cartItemCount => this._cartItemCount.value;
  set cartItemCount(value) => this._cartItemCount.value = value;

  RxInt _wishListItemCount = RxInt(0);
  get wishListItemCount => this._wishListItemCount.value;
  set wishListItemCount(value) => this._wishListItemCount.value = value;

  RxInt _orderCount = RxInt(0);
  get orderCount => this._orderCount.value;
  set orderCount(value) => this._orderCount.value = value;

  CountersModel(){
    cartItemCount = 0;
    wishListItemCount = 0;
    orderCount = 0;
  }

  CountersModel.fromJson(Map<String, dynamic> json) {
    cartItemCount = json['cart_item_count'];
    wishListItemCount = json['wishlist_item_count'];
    orderCount = json['order_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cart_item_count'] = this.cartItemCount;
    data['wishlist_item_count'] = this.wishListItemCount;
    data['order_count'] = this.orderCount;
    return data;
  }
}
