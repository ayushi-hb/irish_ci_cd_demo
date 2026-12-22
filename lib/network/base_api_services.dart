import 'package:dio/dio.dart';

abstract class BaseApiServices {
  Future<dynamic> getApi(String url);

  Future<dynamic> postApi({required String url});

  Future<dynamic> imageApi(FormData data, String url);

  Future<dynamic> qrParamPostApi({required String url});
}
