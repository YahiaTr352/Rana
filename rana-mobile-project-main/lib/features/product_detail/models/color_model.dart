class ColorModel {
  String color;
  String name;

  ColorModel({required this.color, required this.name});

  factory ColorModel.fromJson(Map<String, dynamic> json) => ColorModel(
      color: json['code'],
      name: json['name'],
  );

}
