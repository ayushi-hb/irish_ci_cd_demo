// Route Names
import 'package:flutter/material.dart';
import 'package:irish_holiday/view/auth/forget_password_screen.dart';
import 'package:irish_holiday/view/auth/login_screen.dart';
import 'package:irish_holiday/view/auth/new_password_screen.dart';
import 'package:irish_holiday/view/auth/sign_up_screen.dart';
import 'package:irish_holiday/view/home_screen.dart';
import 'package:irish_holiday/view/inquiry_history_screen.dart';
import 'package:irish_holiday/view/hotel/hotel_detail_screen.dart';
import 'package:irish_holiday/view/hotel/hotel_inquiry_form_screen.dart';
import 'package:irish_holiday/view/hotel/hotel_pdfs_screen.dart';
import 'package:irish_holiday/view/hotel/hotel_photos_screen.dart';
import 'package:irish_holiday/view/package/package_detail_screen.dart';
import 'package:irish_holiday/view/package/package_inquiry_form_screen.dart';
import 'package:irish_holiday/view/package/package_pdfs_screen.dart';
import 'package:irish_holiday/view/splash_screen.dart';

class AppRoutes {
  static const String splashPage = '/splash';
  static const String loginPage = '/login';
  static const String signUpPage = '/signUp';
  static const String homePage = '/home';
  static const String hotelInquiryPage = '/hotelInquiry';
  static const String hotelInquiryDetailPage = '/hotelInquiryDetail';

  static const String hotelInquiryPhotosPage = '/hotelInquiryPhotos';
  static const String hotelInquiryDetailPdfPage = '/hotelInquiryDetailPdf';
  static const String packageInquiryPage = '/packageInquiryPage';

  static const String packageInquiryDetailPage = '/packageInquiryDetailPage';
  static const String packageInquiryDetailPdfPage = '/packageInquiryDetailPdf';
  static const String forgetPasswordView = '/forgetPasswordView';
  static const String newPasswordView = '/newPasswordView';
  static const String inquiryHistoryPage = '/inquiryHistory';
}

// Control our page route flow
Route<dynamic> controller(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.splashPage:
      return MaterialPageRoute(builder: (context) => SplashScreen());
    case AppRoutes.loginPage:
      return MaterialPageRoute(builder: (context) => LoginScreen());
    case AppRoutes.signUpPage:
      return MaterialPageRoute(builder: (context) => SignUpScreen());
    case AppRoutes.homePage:
      return MaterialPageRoute(builder: (context) => HomeScreen());
    case AppRoutes.inquiryHistoryPage:
      return MaterialPageRoute(
          builder: (context) => const InquiryHistoryScreen());
    case AppRoutes.hotelInquiryPage:
      return MaterialPageRoute(builder: (context) => HotelInquiryScreen());
    case AppRoutes.hotelInquiryDetailPage:
      return MaterialPageRoute(
          builder: (context) => HotelInquiryDetailScreen());
    case AppRoutes.hotelInquiryPhotosPage:
      return MaterialPageRoute(
          builder: (context) => AllPhotosHotelScreen(
                photos: [],
              ));
    case AppRoutes.hotelInquiryDetailPdfPage:
      return MaterialPageRoute(
          builder: (context) => HotelDetailsPdfScreen(
                urlPdf: '',
              ));
    case AppRoutes.packageInquiryDetailPage:
      return MaterialPageRoute(
          builder: (context) => PackageInquiryDetailScreen());
    case AppRoutes.packageInquiryPage:
      return MaterialPageRoute(builder: (context) => PackageInquiryScreen());
    case AppRoutes.packageInquiryDetailPdfPage:
      return MaterialPageRoute(
          builder: (context) => PackageDetailsPdfScreen(
                urlPdf: '',
              ));
    case AppRoutes.forgetPasswordView:
      return MaterialPageRoute(builder: (context) => ForgetPasswordScreen());
    case AppRoutes.newPasswordView:
      return MaterialPageRoute(builder: (context) => NewPasswordScreen());
    default:
      throw ('This route name does not exit');
  }
}
