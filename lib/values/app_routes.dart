// Route Names
import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/motion.dart';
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
import 'package:irish_holiday/view/travel_checklist_screen.dart';
import 'package:irish_holiday/view/trip_planner_screen.dart';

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
  static const String travelChecklistPage = '/travelChecklist';
  static const String tripPlannerPage = '/tripPlanner';
}

// Control our page route flow
Route<dynamic> controller(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.splashPage:
      return AppMotion.route(SplashScreen());
    case AppRoutes.loginPage:
      return AppMotion.route(LoginScreen());
    case AppRoutes.signUpPage:
      return AppMotion.route(SignUpScreen());
    case AppRoutes.homePage:
      return AppMotion.route(HomeScreen());
    case AppRoutes.inquiryHistoryPage:
      return AppMotion.route(InquiryHistoryScreen());
    case AppRoutes.travelChecklistPage:
      return AppMotion.route(TravelChecklistScreen());
    case AppRoutes.tripPlannerPage:
      return AppMotion.route(TripPlannerScreen());
    case AppRoutes.hotelInquiryPage:
      return AppMotion.route(HotelInquiryScreen());
    case AppRoutes.hotelInquiryDetailPage:
      return AppMotion.route(HotelInquiryDetailScreen());
    case AppRoutes.hotelInquiryPhotosPage:
      return AppMotion.route(AllPhotosHotelScreen(
        photos: [],
      ));
    case AppRoutes.hotelInquiryDetailPdfPage:
      return AppMotion.route(HotelDetailsPdfScreen(
        urlPdf: '',
      ));
    case AppRoutes.packageInquiryDetailPage:
      return AppMotion.route(PackageInquiryDetailScreen());
    case AppRoutes.packageInquiryPage:
      return AppMotion.route(PackageInquiryScreen());
    case AppRoutes.packageInquiryDetailPdfPage:
      return AppMotion.route(PackageDetailsPdfScreen(
        urlPdf: '',
      ));
    case AppRoutes.forgetPasswordView:
      return AppMotion.route(ForgetPasswordScreen());
    case AppRoutes.newPasswordView:
      return AppMotion.route(NewPasswordScreen());
    default:
      throw ('This route name does not exit');
  }
}
