class PurchaseModel {
  int id;
  String code;
  int userId;
  String paymentType;
  String paymentStatus;
  String paymentStatusString;
  String deliveryStatus;
  String deliveryStatusString;
  double grandTotal;
  String date;
  int productsCount;

  PurchaseModel(
      {required this.id,
        required this.code,
        required this.userId,
        required this.productsCount,
        required this.paymentType,
        required this.paymentStatus,
        required this.paymentStatusString,
        required this.deliveryStatus,
        required this.deliveryStatusString,
        required this.grandTotal,
        required this.date});

  factory PurchaseModel.fromJson(Map<String, dynamic> json) => PurchaseModel(
      id: json['id'],
      code: json['code'],
      productsCount: json['products_count'],
      userId: json['user_id'],
      paymentType: json['payment_type'],
      paymentStatus: json['payment_status'],
      paymentStatusString: json['payment_status_string'],
      deliveryStatus: json['delivery_status'],
      deliveryStatusString: json['delivery_status_string'],
      grandTotal: double.tryParse(json['grand_total'].toString())??0.0,
      date: json['date']
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['code'] = this.code;
    data['user_id'] = this.userId;
    data['payment_type'] = this.paymentType;
    data['payment_status'] = this.paymentStatus;
    data['payment_status_string'] = this.paymentStatusString;
    data['delivery_status'] = this.deliveryStatus;
    data['delivery_status_string'] = this.deliveryStatusString;
    data['grand_total'] = this.grandTotal;
    data['date'] = this.date;
    return data;
  }
}
