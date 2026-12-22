import 'package:flutter/material.dart';
import 'package:irish_holiday/provider/auth_provider.dart';
import 'package:irish_holiday/provider/hotel_provider.dart';
import 'package:irish_holiday/provider/package_provider.dart';
import 'package:irish_holiday/utils/device_size.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/styles.dart';
import 'package:irish_holiday/values/app_routes.dart' as route;
import 'package:irish_holiday/view/splash_screen.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    DeviceSize.init(context);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<HotelInquiryProvider>(
            create: (_) => HotelInquiryProvider()),
        ChangeNotifierProvider<PackageInquiryProvider>(
            create: (_) => PackageInquiryProvider())
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: '',
        onGenerateRoute: route.controller,
        navigatorKey: Services.navigatorKey,
        theme: AppStyles.lightTheme(context),
        home: SplashScreen(),
      ),
    );
  }
}
