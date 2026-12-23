import 'dart:async';
import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/images.dart';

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
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.ink, AppColors.apppdarkGreenColor],
          ),
        ),
        child: Center(
          child: Image.asset(
            AppImages.logo,
            width: 220,
            height: 220,
          ),
        ),
      ),
    );
  }

  void getStatus() async {
    bool? isLoggedIn = await UserData.getLoggedIn();
    Timer(const Duration(seconds: 3), () {
      if (isLoggedIn!) {
        Services.offAll(AppRoutes.homePage);
      } else {
        Services.offAll(AppRoutes.loginPage);
      }
    });
  }
}
