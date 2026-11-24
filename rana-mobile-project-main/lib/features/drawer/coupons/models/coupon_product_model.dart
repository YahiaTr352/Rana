class CouponProductModel {
  int id;
  String name;
  String thumbnailImg;
  String price;
  int currentStock;
  bool status;
  String category;
  bool featured;

  CouponProductModel(
      {required this.id,
        required this.name,
        required this.thumbnailImg,
        required this.price,
        required this.currentStock,
        required this.status,
        required this.category,
        required this.featured});

  factory CouponProductModel.fromJson(Map<String, dynamic> json) => CouponProductModel(
    id: json['id'],
    name: json['name'],
    price: json['price'],
    status: json['status'],
    category: json['category'],
    currentStock: json['current_stock'],
    featured: json['featured'],
    thumbnailImg: json['thumbnail_img']
  );


}
