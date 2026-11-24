class QAModel {
  String question;
  String answer;

  QAModel({required this.question,required this.answer});

  factory QAModel.fromJson(Map<String, dynamic> json) =>
      QAModel(
          question: json['question'],
          answer: json['answer']
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['question'] = this.question;
    data['answer'] = this.answer;
    return data;
  }
}
