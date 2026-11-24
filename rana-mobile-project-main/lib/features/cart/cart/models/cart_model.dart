import 'package:get/get.dart';

class CartModel {
  int id;
  int ownerId;
  int userId;
  int productId;
  String productName;
  String category;
  String? variation;
  String productThumbnailImage;
  double price;
  String currencySymbol;
  int tax;
  int quantity;
  int lowerLimit;
  int upperLimit;
  late RxInt count = quantity.obs;
  RxBool deleteLoading = false.obs;

  CartModel(
      {required this.id,
        required this.ownerId,
        required this.userId,
        required this.category,
        required this.variation,
        required this.productId,
        required this.productName,
        required this.productThumbnailImage,
        required this.price,
        required this.currencySymbol,
        required this.tax,
        required this.quantity,
        required this.lowerLimit,
        required this.upperLimit});

  factory CartModel.fromJson(Map<String, dynamic> json) => CartModel(
      id: json['id'],
      ownerId: json['owner_id'],
      userId: json['user_id'],
      productId: json['product_id'],
      productName: json['product_name'],
      category: json['category'],
      variation: json['variation'],
      productThumbnailImage: json['product_thumbnail_image'],
      price: double.tryParse(json['price'].toString())??0.0,
      currencySymbol: json['currency_symbol'],
      tax: json['tax'],
      quantity: json['quantity'],
      lowerLimit: json['lower_limit'],
      upperLimit: json['upper_limit']
  );



}
