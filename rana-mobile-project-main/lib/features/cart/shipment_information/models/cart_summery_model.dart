class CartSummeryModel {
  String subTotal;
  String tax;
  String shippingCost;
  String discount;
  String grandTotal;
  num grandTotalValue;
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
      subTotal: json['sub_total'],
      tax: json['tax'],
      shippingCost: json['shipping_cost'],
      discount: json['discount'],
      grandTotal: json['grand_total'],
      grandTotalValue: json['grand_total_value'],
      couponCode: json['coupon_code'],
      couponApplied: json['coupon_applied']);


  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['sub_total'] = this.subTotal;
    data['tax'] = this.tax;
    data['shipping_cost'] = this.shippingCost;
    data['discount'] = this.discount;
    data['grand_total'] = this.grandTotal;
    data['grand_total_value'] = this.grandTotalValue;
    data['coupon_code'] = this.couponCode;
    data['coupon_applied'] = this.couponApplied;
    return data;
  }
}
