

class WishListProductDataModel {
  bool isInWishlist;
  int productId;
  int wishlistId;

  WishListProductDataModel({required this.isInWishlist,required this.productId,required this.wishlistId});

  factory WishListProductDataModel.fromJson(Map<String, dynamic> json) => WishListProductDataModel(
    productId: json['product_id'],
    wishlistId: json['wishlist_id'],
    isInWishlist: json['is_in_wishlist']
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['is_in_wishlist'] = this.isInWishlist;
    data['product_id'] = this.productId;
    data['wishlist_id'] = this.wishlistId;
    return data;
  }
}
