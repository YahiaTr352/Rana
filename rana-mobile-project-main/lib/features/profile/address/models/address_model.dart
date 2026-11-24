import 'package:get/get.dart';

class AddressModel {
  int id;
  String address;
  String street;
  int countryId;
  String countryName;
  int cityId;
  String cityName;
  String postalCode;
  String buildingNumber;
  String phone;
  String? countryCode;
  int setDefault;
  bool locationAvailable;
  RxBool deleteLoading = false.obs;
  String floor;
  String apartmentNumber;

  AddressModel(
      {required this.id,
        required this.address,
        required this.street,
        required this.countryId,
        required this.cityId,
        required this.countryName,
        required this.cityName,
        required this.postalCode,
        required this.buildingNumber,
        required this.phone,
        required this.countryCode,
        required this.setDefault,
        required this.locationAvailable,
        required this.floor,
        required this.apartmentNumber,
      });

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
    id: json['id'],
    address: json['address'],
    street: json['street']??'',
    countryId: json['country_id'],
    cityId: json['city_id'],
    countryName: json['country_name'],
    countryCode: json['country_code'],
    cityName: json['city_name']??'',
    postalCode: json['postal_code']??'',
    buildingNumber: json['building']??'',
    phone: json['phone'],
    setDefault: json['set_default'],
    locationAvailable: json['location_available'],
    floor: json['floor'].toString()??'',
    apartmentNumber: json['apartment_number']??'',
  );

}
