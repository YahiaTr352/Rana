
class ReturnedOrderModel {
  int id;
  String status;
  int userId;
  double total;
  int productsCount;
  String date;
  String code;

  ReturnedOrderModel(
      {required this.id,
        required this.status,
        required this.userId,
        required this.total,
        required this.productsCount,
        required this.date,
        required this.code});

  factory ReturnedOrderModel.fromJson(Map<String, dynamic> json) => ReturnedOrderModel(
    id : json['id'],
    status : json['status'],
    userId : json['user_id'],
    total : double.parse(json['total'].toString()),
    productsCount : json['products_count'],
    date : json['date'],
    code : json['code']??'',
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['status'] = this.status;
    data['user_id'] = this.userId;
    data['total'] = this.total;
    data['products_count'] = this.productsCount;
    data['date'] = this.date;
    data['code'] = this.code;
    return data;
  }
}
