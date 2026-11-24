
class BrandModel {
  int id;
  String name;
  String logo;

  BrandModel({required this.id,required this.name, required this.logo});

  factory BrandModel.fromJson(Map<String, dynamic> json) => BrandModel(
      id: json['id'],
      name: json['name'],
      logo: json['logo']
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['logo'] = this.logo;
    return data;
  }
}
