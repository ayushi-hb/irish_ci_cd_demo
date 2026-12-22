import 'package:dio/dio.dart';
import 'package:irish_holiday/network/network_api_services.dart';
import 'package:irish_holiday/values/app_urls.dart';

class HotelRepo {
  final NetworkApiServices _networkApiServices = NetworkApiServices();

  Future<Map<String, dynamic>> deleteHotelApi(Map<String, dynamic> data) async {
    Response response = await _networkApiServices.qrParamPostApi(
        url: AppUrls.deleteHotelApi, param: data);

    return response.data;
  }
}
