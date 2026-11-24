
class AddAddressModel{
  int? addressId;
  int? userId;
  String address;
  String street;
  int countryId;
  int cityId;
  String postalCode;
  String buildingNumber;
  String phone;
  String countryCode;
  String floor;
  String apartmentNumber;

  AddAddressModel({
    this.addressId,
    this.userId,
    required this.address,
    required this.street,
    required this.countryId,
    required this.cityId,
    required this.postalCode,
    required this.buildingNumber,
    required this.phone,
    required this.countryCode,
    required this.floor,
    required this.apartmentNumber,
  });


  Map<String, dynamic> editToJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user_id'] = this.userId;
    data['id'] = this.addressId;
    data['address'] = this.address;
    data['street'] = this.street;
    data['country_id'] = this.countryId;
    data['city_id'] = this.cityId;
    data['postal_code'] = this.postalCode;
    data['phone'] = this.phone;
    data['building'] = this.buildingNumber;
    data['country_code'] = this.countryCode;
    data['floor'] = this.floor;
    data['apartment_number'] = this.apartmentNumber;
    return data;
  }

  Map<String, dynamic> addToJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['address'] = this.address;
    data['street'] = this.street;
    data['country_id'] = this.countryId;
    data['city_id'] = this.cityId;
    data['postal_code'] = this.postalCode;
    data['phone'] = this.phone;
    data['country_code'] = this.countryCode;
    data['building'] = this.buildingNumber;
    data['floor'] = this.floor;
    data['apartment_number'] = this.apartmentNumber;
    return data;
  }
}