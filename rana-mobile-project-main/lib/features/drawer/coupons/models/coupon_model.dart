

import 'package:rana/features/drawer/coupons/models/coupon_product_model.dart';

class CouponModel {
  int id;
  String type;
  String code;
  List<CouponProductModel>? products;
  int discount;
  String discountType;
  String startDate;
  String endDate;

  CouponModel(
      {required this.id,
        required this.type,
        required this.code,
        required this.products,
        required this.discount,
        required this.discountType,
        required this.startDate,
        required this.endDate});

  factory CouponModel.fromJson(Map<String, dynamic> json) => CouponModel(
    id: json['id'],
    type: json['type'],
    code: json['code'],
    discount: json['discount'],
    discountType: json['discount_type'],
    products: json['details']['data'] != null ? List<CouponProductModel>.from(json['details']['data'].map((x) => CouponProductModel.fromJson(x))):null,
    startDate: json['start_date'],
    endDate: json['end_date'],
  );
}

// class Details {
//   String? minBuy;
//   String? maxDiscount;
//
//   Details({this.minBuy, this.maxDiscount});
//
//   Details.fromJson(Map<String, dynamic> json) {
//     minBuy = json['min_buy'];
//     maxDiscount = json['max_discount'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['min_buy'] = this.minBuy;
//     data['max_discount'] = this.maxDiscount;
//     return data;
//   }
// }
