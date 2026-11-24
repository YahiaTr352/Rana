class StateModel {
  int id;
  int countryId;
  String name;

  StateModel({required this.id,required this.countryId,required this.name});

  factory StateModel.fromJson(Map<String, dynamic> json) => StateModel(
      id: json['id'],
      countryId: json['country_id'],
      name: json['name']
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['country_id'] = this.countryId;
    data['name'] = this.name;
    return data;
  }
}
