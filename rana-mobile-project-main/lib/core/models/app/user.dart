import 'package:get/get.dart';

class UserModel {
  int id;
  String type;
  RxString firstName;
  RxString lastName;
  RxString name;
  String email;
  String? avatar;
  RxString avatarOriginal;
  String? phone;
  String? countryCode;
  String? isoCode;

  UserModel(
      {required this.id,
        required this.type,
        required this.name,
        required this.firstName,
        required this.lastName,
        required this.email,
        this.avatar,
        this.countryCode,
        this.isoCode,
        required this.avatarOriginal,
        this.phone});

  getFullName(){
    this.name.value = firstName.value+' '+lastName.value ;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
      id: json['id'],
      type: json['type'],
      firstName: RxString(json['first_name']??''),
      lastName: RxString(json['last_name']??''),
      name: RxString((json['first_name']??'')+' '+(json['last_name']??'')),
      email: json['email'],
      avatar: json['avatar'],
      countryCode: json['country_code'],
      isoCode: json['isoCode'],
      avatarOriginal: RxString(json['avatar_original']??''),
      phone: json['phone'],);


  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['type'] = this.type;
    data['name'] = this.name.value;
    data['first_name'] = this.firstName.value;
    data['last_name'] = this.lastName.value;
    data['email'] = this.email;
    data['avatar'] = this.avatar;
    data['avatar_original'] = this.avatarOriginal.value;
    data['phone'] = this.phone;
    data['country_code'] = this.countryCode;
    data['isoCode'] = this.isoCode;
    print('user to json is ${data}');
    return data;
  }


}
