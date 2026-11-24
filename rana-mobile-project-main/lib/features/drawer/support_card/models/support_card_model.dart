class SupportCardModel {
  int id;
  int code;
  int userId;
  String subject;
  String details;
  List<String> files;
  String status;
  int viewed;
  int clientViewed;
  // String createdAt;
  // String updatedAt;

  SupportCardModel(
      {required this.id,
      required this.code,
      required this.userId,
      required this.subject,
      required this.details,
      required this.files,
      required this.status,
      required this.viewed,
      required this.clientViewed,
      // required this.createdAt,
      // required this.updatedAt
      });

  factory SupportCardModel.fromJson(Map<String, dynamic> json) =>
      SupportCardModel(
        id: json['id'],
        code: json['code'],
        userId: json['user_id'],
        subject: json['subject'],
        details: json['details'],
        files: json['files'].cast<String>(),
        status: json['status'],
        viewed: json['viewed'],
        clientViewed: json['client_viewed'],
        // createdAt: json['created_at'],
        // updatedAt: json['updated_at'],
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['code'] = this.code;
    data['user_id'] = this.userId;
    data['subject'] = this.subject;
    data['details'] = this.details;
    data['files'] = this.files;
    data['status'] = this.status;
    data['viewed'] = this.viewed;
    data['client_viewed'] = this.clientViewed;
    // data['created_at'] = this.createdAt;
    // data['updated_at'] = this.updatedAt;
    return data;
  }
}
