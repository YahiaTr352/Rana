class CountryModel {
  int id;
  String code;
  String name;
  int status;

  CountryModel({required this.id,required  this.code,required  this.name,required  this.status});

  factory CountryModel.fromJson(Map<String, dynamic> json) => CountryModel(
    id: json['id'],
    name: json['name'],
    status: json['status'],
    code: json['code']
  );



  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['code'] = this.code;
    data['name'] = this.name;
    data['status'] = this.status;
    return data;
  }
}
