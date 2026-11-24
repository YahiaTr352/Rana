class ProductModel {
  int id;
  String name;
  String description;
  String thumbnailImage;
  bool hasDiscount;
  String discount;
  double strokedPrice;
  double mainPrice;
  String category;
  num rating;
  int sales;

  ProductModel(
      {required this.id,
        required  this.name,
        required  this.category,
        required  this.description,
        required this.thumbnailImage,
        required this.hasDiscount,
        required this.discount,
        required this.strokedPrice,
        required this.mainPrice,
        required this.rating,
        required this.sales,
      });

  factory ProductModel.fromJson(Map<String, dynamic> json,) =>
      ProductModel(
        id: json["id"]??0,
        name: json["name"]??'',
        category: json["category"]??'',
        description: json["description"]??'',
        thumbnailImage: json["thumbnail_image"]??'',
        discount : json['discount']??'',
        hasDiscount : json['has_discount'],
        strokedPrice : double.tryParse(json['stroked_price'].toString())??0.0,
        mainPrice : double.tryParse(json['main_price'].toString())??0.0,
        rating : json['rating'],
        sales : json['sales'],
      );


  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['thumbnail_image'] = this.thumbnailImage;
    data['has_discount'] = this.hasDiscount;
    data['discount'] = this.discount;
    data['stroked_price'] = this.strokedPrice;
    data['main_price'] = this.mainPrice;
    data['rating'] = this.rating;
    data['sales'] = this.sales;
    return data;
  }
}
