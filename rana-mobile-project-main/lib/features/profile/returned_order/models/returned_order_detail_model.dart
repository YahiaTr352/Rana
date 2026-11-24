
class ReturnedOrderDetailModel {
  int id;
  String code;
  String status;
  int userId;
  double total;
  int productsCount;
  String date;
  String shipment;
  List<OrderItems> orderItems;

  ReturnedOrderDetailModel(
      {required this.id,
        required this.code,
        required this.shipment,
        required this.status,
        required this.userId,
        required this.total,
        required this.productsCount,
        required this.date,
        required this.orderItems});

  factory ReturnedOrderDetailModel.fromJson(Map<String, dynamic> json)=> ReturnedOrderDetailModel(
      id : json['id'],
      code : json['code'],
      status : json['status'],
      userId : json['user_id'],
      total : double.parse(json['total'].toString()),
    shipment:json['shipment_url']!=null?json['shipment_url']:'',
      productsCount : json['products_count'],
      date : json['date'],
      orderItems: List<OrderItems>.from(json["order_items"].map((x) => OrderItems.fromJson(x))),
  );

}

class OrderItems {
  int id;
  int productId;
  double price;
  int quantity;
  String name;
  String description;
  String thumbnailImg;

  OrderItems(
      {required this.id,
        required this.price,
        required this.productId,
        required this.quantity,
        required this.name,
        required this.description,
        required this.thumbnailImg});

  factory OrderItems.fromJson(Map<String, dynamic> json)=> OrderItems(
      id : json['id'],
    productId : json['product_id'],
      price : double.parse(json['price'].toString()),
      quantity : json['quantity'],
      name : json['name'],
      description : json['description'],
      thumbnailImg : json['thumbnail_img']['data'][0]['url'],
  );
}
