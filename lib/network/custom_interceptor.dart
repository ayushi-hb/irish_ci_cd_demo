import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';


class CustomInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    //debugPrint('Custom Interceptor ${response.data}');
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('Error  ${err.error}');
    debugPrint('Error Message ${err.message}');
    debugPrint('Error Response ${err.response.toString()}');
    debugPrint('Error type ${err.type.toString()}');
    if (err.type == DioExceptionType.connectionError) {
      Services.offAll(AppRoutes.noInternetView);
    }

    return super.onError(err, handler);
  }


  
}
class InvalidCredentialsException implements Exception {
  final String message;
  InvalidCredentialsException(this.message);
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException(this.message);
}

class OtherException implements Exception {
  final String message;
  OtherException(this.message);
}

class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

class GeneralException implements Exception {
  final String message;
  GeneralException(this.message);
}