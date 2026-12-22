import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/values/app_urls.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'base_api_services.dart';
import 'custom_interceptor.dart';

class NetworkApiServices extends BaseApiServices {
  static final NetworkApiServices _instance = NetworkApiServices._internal();

  factory NetworkApiServices() => _instance;
  late Dio _dio;

  NetworkApiServices._internal() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        baseUrl: AppUrls.baseUrl,
      ),
    );
    if(kDebugMode){_dio.interceptors.add(PrettyDioLogger(
        request: true, responseBody: true, responseHeader: true));
}
        _dio.interceptors.add(CustomInterceptor());
  }

  Dio get dio => _dio;

  @override
  Future getApi(String url, {Map<String, dynamic>? qp}) async {
    try {
      Response response = await dio
          .get(url, queryParameters: qp)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return response;
      }
    } on DioException catch (e) {
      debugPrint("Error In Dio ${e.type.toString()}");
      debugPrint("Error In Dio ${e.message.toString()}");
      throwException(e);
    }
  }

  @override
  Future postApi({required String url, Map<String, dynamic>? data}) async {
    try {
      Response response =
          await dio.post(url, data: data).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return response;
      }
    } on DioException catch (e) {
      debugPrint("Error In Dio ${e.toString()}");
      debugPrint("Error In Dio ${e.type.toString()}");
      throwException(e);
    }
  }

  @override
  Future qrParamPostApi(
      {required String url, Map<String, dynamic>? param}) async {
    try {
      Response response = await dio
          .post(url, queryParameters: param)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return response;
      }
    } on DioException catch (e) {
      debugPrint("Error In Dio ${e.toString()}");
      debugPrint("Error In Dio ${e.type.toString()}");
      throwException(e);
    }
  }

  @override
  Future imageApi(FormData data, String url) async {
    try {
      Response response =
          await dio.post(url, data: data).timeout(Duration(seconds: 15));

      if (response.statusCode == 200) {
        return response.data;
      }
    } on DioException catch (e,s) {
      debugPrint("Error In Dio ${e.toString()}");
      debugPrint("Error In Dio ${e.type.toString()}");
         debugPrint("Error In Dio ${s.toString()}");
      throwException(e);
    }
  }

  dynamic throwException(DioException e) {
    switch (e.response?.statusCode) {
      case 401:
        throw InvalidCredentialsException(
            e.response?.statusMessage ?? 'Invalid credentials');
      case 404:
        throw NotFoundException(e.response?.statusMessage ?? 'Page not found');
      case 202:
        throw OtherException(
            e.response?.statusMessage ?? 'Other error occurred');
      case 500:
        throw ServerException(
            e.response?.statusMessage ?? 'Internal server error');
      case 409:
        throw 'Already Signed in';
      default:
        throw GeneralException(
            e.response?.statusMessage ?? 'An unknown error occurred');
    }
  }
}
