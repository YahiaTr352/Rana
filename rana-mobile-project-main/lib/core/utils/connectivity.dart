import 'dart:io';

abstract class MyConnectivity {
  static get check async {
    try {
      final result = await InternetAddress.lookup('google.com');
      print('result $result');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException catch (_) {
      return false;
    }
  }
}