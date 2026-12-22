import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:irish_holiday/values/images.dart';
import '../utils/services.dart';
import '../values/app_routes.dart';

class NoInternetView extends StatefulWidget {
  const NoInternetView({super.key});

  @override
  State<NoInternetView> createState() => _NoInternetViewState();
}

class _NoInternetViewState extends State<NoInternetView> {
  @override
  void initState() {
    super.initState();
    InternetConnection().onStatusChange.listen((InternetStatus status) {
      switch (status) {
        case InternetStatus.connected:
          Services.snackBarSuccess(context, 'Connected');
          Future.delayed(
            const Duration(seconds: 1),
            () {
              Services.offAll(AppRoutes.splashPage);
            },
          );
          break;
        case InternetStatus.disconnected:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body: Center(
        child: Image.asset( AppImages.noInternetGif)),
      
    );
  }
}
