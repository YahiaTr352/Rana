import 'color_model.dart';
import 'product_detail_variant_model.dart';

class ProductDetailModel {
  int id;
  String name;
  String addedBy;
  int sellerId;
  int shopId;
  String shopName;
  String category;
  int? categoryId;
  String shopLogo;
  List<PhotoModel> photos;
  List<ColorModel> colors;
  String thumbnailImage;
  // String priceHighLow;
  bool hasDiscount;
  String discount;
  double strokedPrice;
  String mainPrice;
  double calculablePrice;
  String currencySymbol;
  int currentStock;
  String unit;
  double rating;
  int ratingCount;
  int earnPoint;
  String description;
  String videoLink;
  String slug;
  ProductDetailBrand brand;
  String link;
  List<OptionModel> options;
  List<ProductDetailVariantModel> variants;

  ProductDetailModel(
      {required this.id,
      required this.name,
      required this.addedBy,
      required this.sellerId,
      required this.shopId,
      required this.shopName,
      required this.category,
      required this.categoryId,
      required this.shopLogo,
      required this.photos,
      required this.colors,
      required this.slug,
      required this.thumbnailImage,
      required this.hasDiscount,
      required this.discount,
      required this.strokedPrice,
      required this.mainPrice,
      required this.calculablePrice,
      required this.currencySymbol,
      required this.currentStock,
      required this.unit,
      required this.rating,
      required this.ratingCount,
      required this.earnPoint,
      required this.description,
      required this.videoLink,
      required this.brand,
      required this.options,
      required this.variants,
      required this.link});

  factory ProductDetailModel.fromJson(Map<String, dynamic> json,) =>
      ProductDetailModel(
        id: json['id'],
        name: json['name'],
        addedBy: json['added_by'],
        sellerId: json['seller_id'],
        shopId: json['shop_id'],
        shopName: json['shop_name'],
        category: json['category']==null?'':json['category']['name']??'',
        categoryId: json['category']==null?null:json['category']['id'],
        shopLogo: json['shop_logo'],
        thumbnailImage: json['thumbnail_image'],
        slug: json['slug']??'',
        hasDiscount: json['has_discount'],
        discount: json['discount'],
        strokedPrice: double.tryParse(json['stroked_price'].toString())??0.0,
        mainPrice: json['main_price'],
        calculablePrice: double.tryParse(json['calculable_price'].toString())??0.0,
        currencySymbol: json['currency_symbol'],
        currentStock: json['current_stock'],
        unit: json['unit'],
        rating: double.tryParse(json['rating'].toString())??0.0,
        ratingCount: json['rating_count'],
        earnPoint: json['earn_point'],
        description: json['description']??'',
        videoLink: json['video_link'],
        brand: ProductDetailBrand.fromJson(json['brand']),
        link: json['link'],
        photos: List<PhotoModel>.from(json["photos"].map((x) => PhotoModel.fromJson(x))),
        colors: List<ColorModel>.from(json["colors"].map((x) => ColorModel.fromJson(x))),
        options: List<OptionModel>.from(json["choice_options"].map((x) => OptionModel.fromJson(x))),
        variants: List<ProductDetailVariantModel>.from(json["variants"].map((x) => ProductDetailVariantModel.fromJson(x))),
      );
}

class ProductDetailBrand {
  int id;
  String name;
  String logo;

  ProductDetailBrand({required this.id, required this.name, required this.logo});


  factory ProductDetailBrand.fromJson(Map<String, dynamic> json,) =>
      ProductDetailBrand(
        id : json['id'],
        name : json['name'],
        logo : json['logo'],
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['logo'] = this.logo;
    return data;
  }
}

class OptionModel {
  String name;
  String title;
  List<String> options;

  OptionModel({required this.name,required this.title,required this.options});

  factory OptionModel.fromJson(Map<String, dynamic> json) =>OptionModel(
    name: json['name'],
    title: json['title'],
    options: json['options'].cast<String>(),
  );


}


class PhotoModel {
  String path;
  String variant;
  PhotoModel({required this.path,required this.variant});

  factory PhotoModel.fromJson(Map<String, dynamic> json) =>PhotoModel(
    path: json['path'],
    variant: json['variant'],
  );
}