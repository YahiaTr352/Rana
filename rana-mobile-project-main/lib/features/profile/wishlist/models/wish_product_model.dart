
import 'package:get/get.dart';

class WishProductModel {
  int id;
  int productId;
  String name;
  String thumbnailImage;
  double basePrice;
  String category;
  double rating;
  RxBool _fav = true.obs;
  get fav => this._fav.value;
  set fav(value) => this._fav.value = value;

  WishProductModel({required this.category,required this.id,required this.productId,required this.name,required this.thumbnailImage,required this.rating,required this.basePrice});

  factory WishProductModel.fromJson(Map<String, dynamic> json) => WishProductModel(
    id: json['id'],
    productId: json['product']['id'],
    name: json['product']['name'],
    category: json['product']['category'],
    rating: double.tryParse(json['product']['rating'].toString())??0.0,
    basePrice: double.tryParse(json['product']['base_price'].toString())??0.0,
    thumbnailImage: json['product']['thumbnail_image'],
  );

  favOnTap(){
    fav = !fav;
  }
}
