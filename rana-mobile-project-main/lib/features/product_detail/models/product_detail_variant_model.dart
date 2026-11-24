class ProductDetailVariantModel {
  String variant;
  String? sku;
  int qty;
  double price;
  String? thumbnailImage;

  ProductDetailVariantModel({required this.variant, required this.sku,required  this.qty,required  this.price, this.thumbnailImage});

  factory ProductDetailVariantModel.fromJson(Map<String, dynamic> json) => ProductDetailVariantModel(
    price: double.tryParse(json['price'].toString())??0.0,
    qty: json['qty'],
    variant: json['variant'],
    sku: json['sku'],
    thumbnailImage: json['thumbnail_image']
  );


  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['variant'] = this.variant;
    data['sku'] = this.sku;
    data['qty'] = this.qty;
    data['price'] = this.price;
    data['thumbnail_image'] = this.thumbnailImage;
    return data;
  }
}
