import 'package:rana/core/constants/defaults.dart';

class SupportCardReplayModel {
  int id;
  String name;
  int userId;
  String? image;
  String reply;
  String date;
  List<String> files;

  SupportCardReplayModel(
      {required this.id,
        required this.name,
        required this.userId,
        required this.reply,
        required this.date,
        required this.files,
        this.image,});

  factory SupportCardReplayModel.fromJson(Map<String, dynamic> json) =>
      SupportCardReplayModel(
          id: json['id'],
          userId: json['user_id'],
          reply: json['reply'],
          files: json['files'].cast<String>(),
          name: json['name'],
          date: json['date'],
          image : json['image']??Default.anonymousUserImage
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['reply'] = this.reply;
    data['files'] = this.files;
    return data;
  }
}
