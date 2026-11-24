class NotificationModel {
  bool isRead;
  String title;
  String text;
  String itemType;
  String createdAt;
  String item_type_id;

  NotificationModel(
      {
        required this.title,
        required this.text,
        required this.createdAt,
        required this.itemType,
        required this.isRead,
        required this.item_type_id
      });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
        title: json['title'],
        text: json['text'],
        createdAt: json['created_at'],
        itemType: json['item_type'],
        item_type_id:json['item_type_id'].toString(),
        isRead: json["is_read"]==0?false:true
    );
  }
}