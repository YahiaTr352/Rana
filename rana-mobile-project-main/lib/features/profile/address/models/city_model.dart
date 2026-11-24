class CityModel {
  int id;
  int stateId;
  String name;

  CityModel({required this.id, required this.stateId,required this.name});

  factory CityModel.fromJson(Map<String, dynamic> json) => CityModel(
      id: json['id'],
      stateId: json['state_id'],
      name: json['name']
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['state_id'] = this.stateId;
    data['name'] = this.name;
    return data;
  }
}
