
class FlashDealModel {
  int id;
  String title;
  DateTime date;
  int days;
  int hours;
  int seconds;
  int minutes;
  String banner;


  FlashDealModel(
      {required this.id,
        required this.title,
        required this.date,
        required this.banner,
        required this.seconds,
        required this.days,
        required this.hours,
        required this.minutes,
      });

  factory FlashDealModel.fromJson(Map<String, dynamic> json) => FlashDealModel(
    id: json['id'],
    title: json['title'],
    date: DateTime.fromMillisecondsSinceEpoch(json['date'] * 1000),
    banner: json['banner'],
    minutes: 0,
    hours: 0,
    days: 0,
    seconds: 0,
  );
}
