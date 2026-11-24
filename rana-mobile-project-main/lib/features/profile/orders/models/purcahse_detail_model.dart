class PurchaseDetailModel {
  int id;
  String code;
  int userId;
  ShippingAddress shippingAddress;
  String paymentType;
  int pickupPoint;
  String shippingType;
  String shippingTypeString;
  String paymentStatus;
  String paymentStatusString;
  String deliveryStatus;
  String deliveryStatusString;
  double grandTotal;
  double planeGrandTotal;
  double couponDiscount;
  double shippingCost;
  double subtotal;
  double tax;
  String date;
  bool cancelRequest;
  bool manuallyPayable;

  PurchaseDetailModel(
      {required this.id,
        required this.code,
        required this.userId,
        required this.shippingAddress,
        required this.paymentType,
        required this.pickupPoint,
        required this.shippingType,
        required this.shippingTypeString,
        required this.paymentStatus,
        required this.paymentStatusString,
        required this.deliveryStatus,
        required this.deliveryStatusString,
        required this.grandTotal,
        required this.planeGrandTotal,
        required this.couponDiscount,
        required this.shippingCost,
        required this.subtotal,
        required this.tax,
        required this.date,
        required this.cancelRequest,
        required this.manuallyPayable});

  factory PurchaseDetailModel.fromJson(Map<String, dynamic> json) => PurchaseDetailModel(
      id: json['id'],
      code: json['code'],
      userId: json['user_id'],
      shippingAddress: ShippingAddress.fromJson(json['shipping_address']),
      paymentType: json['payment_type'],
      pickupPoint: json['pickup_point']??0,
      shippingType: json['shipping_type'],
      shippingTypeString: json['shipping_type_string'],
      paymentStatus: json['payment_status'],
      paymentStatusString: json['payment_status_string'],
      deliveryStatus: json['delivery_status'],
      deliveryStatusString: json['delivery_status_string'],
      grandTotal: double.tryParse(json['grand_total'].toString())??0.0,
      planeGrandTotal: double.tryParse(json['plane_grand_total'].toString())??0.0,
      couponDiscount: double.tryParse(json['coupon_discount'].toString())??0.0,
      shippingCost: double.tryParse(json['shipping_cost'].toString())??0.0,
      subtotal: double.tryParse(json['subtotal'].toString())??0.0,
      tax: double.tryParse(json['tax'].toString())??0.0,
      date: json['date'],
      cancelRequest: json['cancel_request'],
      manuallyPayable: json['manually_payable']);
}

class ShippingAddress {
  String name;
  String email;
  String address;
  String country;
  String street;
  String city;
  String postalCode;
  String phone;

  ShippingAddress(
      {required this.name,
        required this.email,
        required this.address,
        required this.country,
        required this.city,
        required this.street,
        required this.postalCode,
        required this.phone});

  factory ShippingAddress.fromJson(Map<String, dynamic> json) => ShippingAddress(
      name: json['name'],
      email: json['email'],
      address: json['address'],
      country: json['country'],
      street: json['street']??'',
      city: json['city'],
      postalCode: json['postal_code'],
      phone: json['phone']);
}
