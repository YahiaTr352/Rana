import 'package:flutter/material.dart';
import 'package:get/get.dart';

extension RangeValuesUtils on RangeValues{
   String get priceRange => this.start.toInt().toString()+" " + 'S.P'.tr+'  -  '+this.end.toInt().toString()+" "+'S.P'.tr;
   RangeValues toInt() => RangeValues(this.start.truncateToDouble(),this.end.truncateToDouble());
} 