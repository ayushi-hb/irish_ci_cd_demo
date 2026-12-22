import 'dart:async';
import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/images.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:irish_holiday/values/user_data.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    getStatus();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body:  Image.asset(
        AppImages.splashBG,
        fit: BoxFit.fill,
        width: double.infinity,
      ),
    );
  }

  void getStatus() async {
    bool? isLoggedIn = await UserData.getLoggedIn();
    final connectivityResult = await (Connectivity().checkConnectivity());

    Timer(const Duration(seconds: 3), () {
      if (connectivityResult == ConnectivityResult.none) {
        Services.offAll( AppRoutes.noInternetView);
      } else {
        if (isLoggedIn!) {
          Services.offAll( AppRoutes.homePage);
        } else {
          Services.offAll( AppRoutes.loginPage);
        }
      }
    });
  }
}
