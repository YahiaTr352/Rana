
class CategoryModel {
  final int id;
  final String name;
  final String banner;
  final String icon;
  final int productsCount;
  final int numberOfChildren;

  CategoryModel({required this.id,required this.numberOfChildren,required this.name,required this.banner,required this.icon,required this.productsCount});

  factory CategoryModel.fromJson(Map<String, dynamic> json,) =>
      CategoryModel(
        id: json["id"]??0,
        name: json["name"]??'',
        banner: json["banner"]??'',
        icon: json["icon"]??'',
        productsCount: json["products_count"]??0,
        numberOfChildren: json["number_of_children"]??0,
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['banner'] = this.banner;
    data['icon'] = this.icon;
    data['products_count'] = this.productsCount;
    return data;
  }
}
