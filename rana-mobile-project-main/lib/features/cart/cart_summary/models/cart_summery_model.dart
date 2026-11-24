class CartSummeryModel {
  double subTotal;
  double tax;
  double shippingCost;
  double discount;
  double grandTotal;
  double grandTotalValue;
  String? couponCode;
  bool couponApplied;

  CartSummeryModel(
      {required this.subTotal,
        required this.tax,
        required this.shippingCost,
        required this.discount,
        required this.grandTotal,
        required this.grandTotalValue,
        required this.couponCode,
        required this.couponApplied});

  factory CartSummeryModel.fromJson(Map<String, dynamic> json) => CartSummeryModel(
      subTotal: double.tryParse(json['sub_total'].toString())??0.0,
      tax: double.tryParse(json['tax'].toString())??0.0,
      shippingCost: double.tryParse(json['shipping_cost'].toString())??0.0,
      discount: double.tryParse(json['discount'].toString())??0.0,
      grandTotal: double.tryParse(json['grand_total'].toString())??0.0,
      grandTotalValue: double.tryParse(json['grand_total_value'].toString())??0.0,
      couponCode: json['coupon_code'],
      couponApplied: json['coupon_applied']);


}
