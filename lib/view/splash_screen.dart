import 'dart:async';
import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/utils/motion.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/images.dart';

import 'package:irish_holiday/values/user_data.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.slow,
    );
    _scale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.forward();
    getStatus();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration:  BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.ink, AppColors.apppdarkGreenColor],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(
              scale: _scale,
              child: Image.asset(
                AppImages.logo,
                width: 220,
                height: 220,
              ),
            ),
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
