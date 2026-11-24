
class ShipmentMethodModel{
  String name;
  String value;
  String logo;

  ShipmentMethodModel({required this.name,required this.value,required this.logo});

  factory ShipmentMethodModel.fromJson(Map<String, dynamic> json,) =>
      ShipmentMethodModel(
         name: json["name"]??'',
         value: json["value"]??'',
         logo: json["logo"]??'',
      );
}