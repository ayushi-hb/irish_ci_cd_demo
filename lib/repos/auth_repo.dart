import 'package:dio/dio.dart';
import 'package:irish_holiday/model/login_model.dart';
import 'package:irish_holiday/model/sign_up_model.dart';
import 'package:irish_holiday/network/network_api_services.dart';
import 'package:irish_holiday/values/app_urls.dart';

class AuthRepo {
 final NetworkApiServices _networkApiServices = NetworkApiServices();

  Future<LoginModel> login(Map<String, dynamic> data) async {
    Response response =
        await _networkApiServices.postApi(url:AppUrls.login, data: data);
    return LoginModel.fromJson(response.data);
  }
  Future<Map<String, dynamic>> signUpEmailverifcation(Map<String, dynamic> data) async {
    Response response = await _networkApiServices.postApi(
        url: AppUrls.signUpEmailVerify, data: data);

    return response.data;
  }
  Future<SignUpModel> signUp(Map<String, dynamic> data) async {
    Response response =
        await _networkApiServices.postApi(url:AppUrls.signUp, data: data);
    return SignUpModel.fromJson(response.data);
  }

    Future<Map<String, dynamic>> forgetPasswordEmailverifcation(Map<String, dynamic> data) async {
    Response response = await _networkApiServices.postApi(
        url: AppUrls.forgotpassSendOTP, data: data);

    return response.data;
  }

  
    Future<Map<String, dynamic>> resetPassword(Map<String, dynamic> data) async {
    Response response = await _networkApiServices.postApi(
        url: AppUrls.resetPassword, data: data);

    return response.data;
  }
}