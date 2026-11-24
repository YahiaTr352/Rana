class AppSelectionModel {
  dynamic id;
  String? title;
  Function? callBack;
  AppSelectionModel({required this.id, this.title='',  this.callBack});

  AppSelectionModel.fromJson(json) {
    id = json['id'];
    title = json['name'];
  }
}



