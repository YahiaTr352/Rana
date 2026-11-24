class ReviewModel {
  int userId;
  String userName;
  String avatar;
  double rating;
  String comment;
  String time;

  ReviewModel(
      {required this.userId,
        required this.userName,
        required this.avatar,
        required this.rating,
        required this.comment,
        required this.time});

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
      userId: json['user_id'],
      userName: json['user_name'],
      avatar: json['avatar'],
      rating: double.tryParse(json['rating'].toString())!,
      comment: json['comment'],
      time: json['time']);


  Map<String, dynamic> toJson(String productId) {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['product_id'] = productId;
    data['rating'] = this.rating;
    data['comment'] = this.comment;
    return data;
  }
}
