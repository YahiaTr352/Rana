import 'model.dart';

enum ErrorCode {
  CANCELED,
  NO_INTERNET,
  UN_AUTHORIZED,
  VALIDATION_ERROR,
  SERVER_ERROR,
  NOT_ENOUGH_MONEY,
}

class ResponseModel extends Model {
  var data;
  late int? status;
  late bool success;
  late bool? result;
  dynamic message;
  dynamic extra;
  ErrorCode? code;

  ResponseModel({this.status, this.data, this.message, this.code,required this.success,this.result,this.extra});

  @override
  ResponseModel.fromJson(Map<String, dynamic> json,{String? extra}) {
    status = json['status'] ?? 200;
    success = json['success'] ?? false;
    result = json['result'];
    message = json['message'] ?? 'IDK';
    data = json['data'];
    this.extra = json[extra??'extra'];
  }

  ErrorCode? getCode(String? code) {
    if (code != null) {
      return ErrorCode.values
          .firstWhere((element) => element.name == code, orElse: null);
    }
    return null;
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['data'] = this.data;
    data['message'] = this.message;
    return data;
  }
}
