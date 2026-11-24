class PurchaseItemModel {
  int id;
  int productId;
  String productName;
  String category;
  String? variation;
  double price;
  double tax;
  double shippingCost;
  double couponDiscount;
  int quantity;
  String paymentStatus;
  String paymentStatusString;
  String deliveryStatus;
  String deliveryStatusString;
  bool refundSection;
  bool refundButton;
  String refundLabel;
  String image;
  int refundRequestStatus;

  PurchaseItemModel(
      {required this.id,
        required this.productId,
        required this.productName,
        required this.category,
        required this.image,
        this.variation,
        required this.price,
        required this.tax,
        required this.shippingCost,
        required this.couponDiscount,
        required this.quantity,
        required this.paymentStatus,
        required this.paymentStatusString,
        required this.deliveryStatus,
        required this.deliveryStatusString,
        required this.refundSection,
        required this.refundButton,
        required this.refundLabel,
        required this.refundRequestStatus});

  factory PurchaseItemModel.fromJson(Map<String, dynamic> json) => PurchaseItemModel(
      id: json['id'],
      productId: json['product_id'],
      productName: json['product_name'],
      image: json['thumbnail_image']??'',
      category: json['category']??'',
      variation:  json['variation'],
      price: double.tryParse(json['price'].toString())??0.0,
      tax: double.tryParse(json['tax'].toString())??0.0,
      shippingCost: double.tryParse(json['shipping_cost'].toString())??0.0,
      couponDiscount: double.tryParse(json['coupon_discount'].toString())??0.0,
      quantity: json['quantity'],
      paymentStatus: json['payment_status'],
      paymentStatusString: json['payment_status_string'],
      deliveryStatus: json['delivery_status'],
      deliveryStatusString: json['delivery_status_string'],
      refundSection: json['refund_section'],
      refundButton: json['refund_button'],
      refundLabel: json['refund_label'],
      refundRequestStatus: json['refund_request_status']);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['product_id'] = this.productId;
    data['product_name'] = this.productName;
    data['variation'] = this.variation;
    data['price'] = this.price;
    data['tax'] = this.tax;
    data['shipping_cost'] = this.shippingCost;
    data['coupon_discount'] = this.couponDiscount;
    data['quantity'] = this.quantity;
    data['payment_status'] = this.paymentStatus;
    data['payment_status_string'] = this.paymentStatusString;
    data['delivery_status'] = this.deliveryStatus;
    data['delivery_status_string'] = this.deliveryStatusString;
    data['refund_section'] = this.refundSection;
    data['refund_button'] = this.refundButton;
    data['refund_label'] = this.refundLabel;
    data['refund_request_status'] = this.refundRequestStatus;
    return data;
  }
}
