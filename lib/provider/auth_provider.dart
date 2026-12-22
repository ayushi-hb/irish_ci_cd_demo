import 'dart:async';

import 'package:flutter/material.dart';
import 'package:irish_holiday/model/login_model.dart';
import 'package:irish_holiday/model/sign_up_model.dart';
import 'package:irish_holiday/network/custom_interceptor.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/user_data.dart';
import 'package:irish_holiday/view/auth/forget_password_otp_widget.dart';
import 'package:irish_holiday/view/auth/otp_widget.dart';

import '../repos/auth_repo.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepo _authRepo = AuthRepo();

  TextEditingController loginEmailController = TextEditingController();
  TextEditingController loginPasswordController = TextEditingController();

  TextEditingController signUpEmailController = TextEditingController();
  TextEditingController signUpNewPasswordController = TextEditingController();
  TextEditingController signUpConfirmPasswordController =
      TextEditingController();

  TextEditingController forgetEmailController = TextEditingController();
  TextEditingController forgetNewPasswordController = TextEditingController();
  TextEditingController forgetConfirmPasswordController =
      TextEditingController();

  TextEditingController forgetPasswordEmailOtpController =
      TextEditingController();

  TextEditingController signUpEmailOtpController = TextEditingController();

  bool _isResendEnabled = false;
  int _countdown = 0;
  Timer? _timer;
  bool hasError = false;
  bool isverify = false;

  bool get isResendEnabled => _isResendEnabled;

  int get countdown => _countdown;

  void startEmailVerificationCountdown() {
    _isResendEnabled = false;
    _countdown = 60;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        _countdown--;
        notifyListeners();
      } else {
        _isResendEnabled = true;
        _timer?.cancel();
        notifyListeners();
      }
    });
  }

  void resetCountDown() {
    _timer?.cancel();
    _isResendEnabled = true;
    _countdown = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
    signUpEmailController.dispose();
    signUpEmailOtpController.dispose();
    signUpNewPasswordController.dispose();
    signUpConfirmPasswordController.dispose();
    loginEmailController.dispose();
    loginPasswordController.dispose();
    forgetEmailController.dispose();
    forgetNewPasswordController.dispose();
    forgetConfirmPasswordController.dispose();
    forgetPasswordEmailOtpController.dispose();
    signUpEmailOtpController.dispose();
    isverify = false;

    super.dispose();
  }

  bool isLoading = false;


  void setLoading(bool newVal) {isLoading = newVal;
  notifyListeners();
  } 
  int? SignUpOtpId;
  int? forgetPasswordOtpId;

  Future<void> createUser({required BuildContext context}) async {
    setLoading(true);

    Map<String, dynamic> data = {
      'email': signUpEmailController.text,
    };

    try {
      Map<String, dynamic> registerResponse =
          await _authRepo.signUpEmailverifcation(data);

      if (registerResponse['status'] == 200) {
        SignUpOtpId = registerResponse['otp'];
        Services.snackBarSuccess(context, 'OTP Send Successfully');
        Services.showCommonDialog(
          context: context,
          widget: EmailOTPDialog(),
        );
        setLoading(false);
        signUpEmailOtpController.clear();
      } else {
        setLoading(true);
        Services.snackBarError(context, registerResponse['message']!);
      }
    } catch (e) {
      Services.snackBarError(context, e.toString());
    }
  }

  Future<void> signUpResendOtp({required BuildContext context}) async {
    setLoading(true);

    try {
      Map<String, dynamic> data = {
        'email': signUpEmailController.text,
      };

      Map<String, dynamic> registerResponse =
          await _authRepo.signUpEmailverifcation(data);
      startEmailVerificationCountdown();

      if (registerResponse['status'] == 200) {
        SignUpOtpId = registerResponse['otp'];
      } else {
        setLoading(true);
        Services.snackBarError(context, registerResponse["message"]!);
      }
    } catch (e) {
      setLoading(false);
    }
    setLoading(false);
  }

  Future<void> signUp({required BuildContext context}) async {
    Map<String, dynamic> data = {
      'email': signUpEmailController.text,
      'password': signUpNewPasswordController.text,
      'confirm_password': signUpConfirmPasswordController.text,
    };

    setLoading(true);
    try {
      SignUpModel signUpResponse = await _authRepo.signUp(data);

      if (signUpResponse.status == 200) {
        Services.offAll(AppRoutes.loginPage);
        setLoading(false);
        Services.snackBarSuccess(context, 'User  In Successfully.');
      }
    } on InvalidCredentialsException catch (e) {
      Services.snackBarError(context, e.message);
    } on NotFoundException catch (e) {
      Services.snackBarError(context, e.message);
    } on OtherException catch (e) {
      Services.snackBarError(context, e.message);
    } catch (e) {
      Services.snackBarError(context, "Something went wrong!");
    } finally {
      setLoading(false);
    }
  }

  Future<void> login({required BuildContext context}) async {
    Map<String, dynamic> data = {
      'email': loginEmailController.text,
      'password': loginPasswordController.text,
    };

    setLoading(true);
    try {
      LoginModel loginResponse = await _authRepo.login(data);

      if (loginResponse.status == 200) {
        UserData.setLoggedIn(true);
        loginEmailController.clear();
        loginPasswordController.clear();
        UserData.setUserId(loginResponse.user!.id!);
        Services.offAll(AppRoutes.homePage);
        setLoading(false);
        Services.snackBarSuccess(context, 'User Logged In Successfully.');
      }
    } on InvalidCredentialsException catch (e) {
      Services.snackBarError(context, e.message);
    } on NotFoundException catch (e) {
      Services.snackBarError(context, e.message);
    } on OtherException catch (e) {
      Services.snackBarError(context, e.message);
    } catch (e) {
      Services.snackBarError(context, "Something went wrong!");
    } finally {
      setLoading(false);
    }
  }

  Future<void> forgetPasswordEmail({required BuildContext context}) async {
    setLoading(true);

    Map<String, dynamic> data = {
      'email': forgetEmailController.text,
    };

    try {
      Map<String, dynamic> response =
          await _authRepo.forgetPasswordEmailverifcation(data);

      if (response['status'] == 200) {
        forgetPasswordOtpId = response['otp'];
        Services.snackBarSuccess(context, 'OTP Send Successfully');
        Services.showCommonDialog(
          context: context,
          widget: FrogetPasswordEmailOTPDialog(),
        );
        setLoading(false);
        forgetPasswordEmailOtpController.clear();
      } else {
        setLoading(true);
        Services.snackBarError(context, response['message']!);
      }
    } catch (e) {
      Services.snackBarError(context, e.toString());
    }
  }

  Future<void> forgetPasswordResendOtp({required BuildContext context}) async {
    setLoading(true);

    try {
      Map<String, dynamic> data = {
        'email': forgetEmailController.text,
      };

      Map<String, dynamic> registerResponse =
          await _authRepo.forgetPasswordEmailverifcation(data);
      startEmailVerificationCountdown();

      if (registerResponse['status'] == 200) {
        SignUpOtpId = registerResponse['otp'];
      } else {
        setLoading(true);
        Services.snackBarError(context, registerResponse["message"]!);
      }
    } catch (e) {
      setLoading(false);
    }
    setLoading(false);
  }

  Future<void> resetPassword({required BuildContext context}) async {
    setLoading(true);

    Map<String, dynamic> data = {
      'email': forgetEmailController.text,
      'new_password': forgetNewPasswordController.text,
      'confirm_password': forgetConfirmPasswordController.text,
    };

    try {
      Map<String, dynamic> response = await _authRepo.resetPassword(data);

      if (response['status'] == 200) {
        Services.snackBarSuccess(context, response['message']!);
        Services.to(AppRoutes.loginPage);
        forgetEmailController.clear();
        forgetNewPasswordController.clear();
        forgetConfirmPasswordController.clear();

        setLoading(false);
      } else {
        setLoading(true);
        Services.snackBarError(context, response['message']!);
      }
    } catch (e) {
      Services.snackBarError(context, e.toString());
    }
  }

  void clearAll() {
    signUpEmailController.clear();
    signUpEmailOtpController.clear();
    signUpNewPasswordController.clear();
    signUpConfirmPasswordController.clear();
    loginEmailController.clear();
    loginPasswordController.clear();
    forgetEmailController.clear();
    forgetNewPasswordController.clear();
    forgetConfirmPasswordController.clear();
    forgetPasswordEmailOtpController.clear();
    signUpEmailOtpController.clear();
    isverify = false;
    notifyListeners();
  }
}
