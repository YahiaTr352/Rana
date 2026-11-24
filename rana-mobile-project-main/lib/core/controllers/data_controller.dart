import 'dart:developer';

import 'package:get/get.dart' hide GetConnect, Response, FormData;
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:rana/core/constants/localization.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../routes.dart';
import '/core/constants/api.dart';
import '../models/general/response_model.dart';
import 'app_controller.dart';

class DataController extends GetxService {
  AppController appController = Get.find();

  final bool withLog;
  DataController({this.withLog = true});
  //################### STORAGE ######################
  Future<String> get localPath async {
    final path = await getApplicationDocumentsDirectory();
    return path.path;
  }

  Future<File> localFile(String name) async {
    final file = await localPath;
    return new File('$file/$name');
  }

  //#################### API ########################
  Dio dio = Dio();

  Map<String, dynamic> get header => {
    'Authorization': 'Bearer ${appController.token}',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Accept-Language': appController.locale ==AppLocalization.Ar?'sa':appController.locale.value,
  };

  //==================== POST =======================
  Future<ResponseModel> postData({
    required String url,
    required body,
    Map<String, dynamic>? param,
    bool isFullURL = false,
    CancelToken? cancel,
    String? extraAttribute
  }) async {
    Response response;
    try {
      if (withLog) {
        log(isFullURL ? url : API.baseUrl + url);
        log('$body');
        if (body is FormData) {
          log('${body.fields}');
          log('${body.files}');
        }
        log('$param');
      }
      response = await dio.post(
        isFullURL ? url : API.baseUrl + url,
        data: body,
        options: Options(headers: header, contentType: 'Application/json'),
        queryParameters: param,
        cancelToken: cancel,
      );
      if (withLog) {
        log('--------------- dataController ---------------');
        log(response.data.toString(), name: 'result');
      }
      if (response.data == null) throw 'connection error';
      return ResponseModel.fromJson(response.data,extra: extraAttribute);
    } catch (error) {
      if (error is DioError) {
        if (withLog) {
          log(error.toString());
          log('${error.response}');
        }
        return handlingDioError(error);
      }
      if(error is SocketException){
        return ResponseModel(success: false, message: 'No Internet');
      }
      return ResponseModel(success: false, message: error.toString());
    }
  }

  //================= GET ============================
  Future<ResponseModel> getData({
    required String url,
    Map<String, dynamic>? param,
    bool isFullURL = false,
    CancelToken? cancel,
    String? extraAttribute
  }) async {
    Response response;
    try {
      if (withLog) {
        log(isFullURL ? url : API.baseUrl + url);
        log('$param');
      }
      log('$header');
      response = await dio.get(
        isFullURL ? url : API.baseUrl + url,
        options: Options(headers: header),
        queryParameters: param,
        cancelToken: cancel,
      );
      if (withLog) {
        log('--------------- dataController ---------------');
        log('${response.data}');
      }
      if (response.data == null) throw '';
      return ResponseModel.fromJson(response.data,extra: extraAttribute);
    } catch (error) {
      if (withLog) {
        log('--------------- dataController ---------------');
        log(error.toString());
      }
      if (error is DioError) {
        if (withLog) {
          log('here');
          log('${error.response}');
        }
        return handlingDioError(error);
      }
      if(error is SocketException){
        return ResponseModel(success: false, message: 'No Internet');
      }
      return ResponseModel(success: false, message: error.toString());
    }
  }

  //======================= PUT =====================
  Future<ResponseModel> putData({
    required String url,
    body,
    Map<String, dynamic>? param,
    bool isFullURL = false,
    CancelToken? cancel,
    String? extraAttribute
  }) async {
    Response response;
    if (withLog) {
      log(isFullURL ? url : API.baseUrl + url);
      log('$body');
      if (body is FormData) {
        log('${body.fields}');
        log('${body.files}');
      }
      log('$param');
    }
    try {
      response = await dio.put(
        isFullURL ? url : API.baseUrl + url,
        data: body ?? "",
        options: Options(headers: header),
        queryParameters: param,
        cancelToken: cancel,
      );
      if (withLog) {
        log('--------------- dataController ---------------');
        log('################');
        log(response.data);
        log('################');
      }
      if (response.data == null) throw 'connection error';
      ResponseModel data = ResponseModel.fromJson(response.data,extra: extraAttribute);
      return data;
    } catch (error) {
      if (error is DioError) {
        return handlingDioError(error);
      }
      return ResponseModel(success: false, message: error.toString());
    }
  }

  //======================= DELETE =====================
  Future<ResponseModel> deleteData({
    required String url,
    body,
    Map<String, dynamic>? param,
    bool isFullURL = false,
    CancelToken? cancel,
    String? extraAttribute
  }) async {
    Response response;
    if (withLog) {
      log(isFullURL ? url : API.baseUrl + url);
      log('$body');
      if (body is FormData) {
        log('${body.fields}');
        log('${body.files}');
      }
      log('$param');
    }
    try {
      response = await dio.delete(
        isFullURL ? url : API.baseUrl + url,
        data: body ?? "",
        options: Options(headers: header),
        queryParameters: param,
        cancelToken: cancel,
      );
      if (withLog) {
        log('--------------- dataController ---------------');
        log('${response.data}');
      }
      if (response.data == null) throw 'connection error';
      ResponseModel data = ResponseModel.fromJson(response.data,extra: extraAttribute);
      return data;
    } catch (error) {
      if (error is DioError) {
        return handlingDioError(error);
      }
      if(error is SocketException){
        return ResponseModel(success: false, message: 'No Internet');
      }

      return ResponseModel(success: false, message: error.toString());
    }
  }

  //==================== Download File ==================
  downloadFile({
    required String fileUrl,
    RxDouble? received,
    CancelToken? cancel,
  }) async {
    try {
      Response response = await dio.get(
        fileUrl,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: false,
          validateStatus: (status) {
            return status! < 500;
          },
        ),
        onReceiveProgress: received == null
            ? null
            : (int i, int j) {
          received.value = i / j;
          log( '${i / j}');
        },
        cancelToken: cancel,
      );
      File file = await localFile(Uuid().v1() + '.' + fileUrl.split('.').last);
      var raf = file.openSync(mode: FileMode.write);
      // response.data is List<int> type
      raf.writeFromSync(response.data);
      await raf.close();
      log(file.path);
      return file.path;
    } catch (e) {
      log(e.toString());
      return null;
    }
  }

  ResponseModel handlingDioError(DioError error) {
    switch (error.type) {
      case DioErrorType.cancel:
        return ResponseModel(success: false, code: ErrorCode.CANCELED);
      case DioErrorType.connectTimeout:
        return ResponseModel(
          success: false,
          message: 'No Internet',
          code: ErrorCode.NO_INTERNET,
        );
      case DioErrorType.receiveTimeout:
        return ResponseModel(
          success: false,
          message: 'No Internet',
          code: ErrorCode.NO_INTERNET,
        );
      case DioErrorType.sendTimeout:
        return ResponseModel(
          success: false,
          message: 'No Internet',
          code: ErrorCode.NO_INTERNET,
        );
      case DioErrorType.response:
        switch (error.response!.statusCode) {
          case 403:

            Nav.offAll(Pages.login);
            //TODO: unauth
            return ResponseModel(
              success: false,
              message: 'No Auth'.tr,
              code: ErrorCode.UN_AUTHORIZED,
            );
          case 422:
          //TODO:
            return ResponseModel.fromJson(error.response!.data)
              ..code = ErrorCode.VALIDATION_ERROR;
          case 500:
            return ResponseModel(
              success: false,
              code: ErrorCode.SERVER_ERROR,
              message: 'Server Error',
            );
          default:
            if (error.response != null && error.response!.data != null) {
              try {
                return ResponseModel.fromJson(error.response!.data);
              } catch (_) {}
            }
            return ResponseModel(success: false, message: 'Unknown Error');
        }
      case DioErrorType.other:
        if (error.message.contains('SocketException') || error.message.contains('Connection reset by peer')) {
          return ResponseModel(
            success: false,
            message: 'No Internet',
            code: ErrorCode.NO_INTERNET,
          );
        }
        return ResponseModel(success: false, message: 'Unknown Error');
      default:
        return ResponseModel(success: false, message: 'Unknown Error');
    }
  }
}
