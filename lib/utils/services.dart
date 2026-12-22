import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:irish_holiday/custom_widget/gf_toast.dart';
import 'package:irish_holiday/utils/extensions.dart';

class Services {
  // Private named constructor
  Services._internal();

  // Singleton instance
  static final Services _instance = Services._internal();

  // Factory constructor to return the singleton instance
  factory Services() {
    return _instance;
  }

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future<dynamic> to(String nextScreen, {Map<String, String>? data}) {
    return navigatorKey.currentState!.pushNamed(nextScreen, arguments: data);
  }

  static Future<void> off(BuildContext context, String nextScreen) async {
    navigatorKey.currentState!.pushReplacementNamed(nextScreen);
  }

  static void popUntilHomePage() {
    navigatorKey.currentState!.popUntil((route) => route.isFirst);
  }

  static void offAll(String nextScreen) {
    navigatorKey.currentState!
        .pushNamedAndRemoveUntil(nextScreen, (route) => false);
  }

  static void popUntil(String route) {
    navigatorKey.currentState!.popUntil(ModalRoute.withName(route));
  }

  static Future<void> back() async {
    navigatorKey.currentState!.pop();
  }

  static void snackBarSuccess(BuildContext context, String value) {
    GFToast.showToast(value, context,
        toastPosition: GFToastPosition.TOP, backgroundColor: Colors.green);
  }

  static void snackBarError(BuildContext context, String value) {
    GFToast.showToast(value, context,
        toastPosition: GFToastPosition.TOP, backgroundColor: Colors.red);
  }

  static Future<bool> validateForm(GlobalKey<FormState> formKey) async {
    final isValid = formKey.currentState!.validate();
    if (!isValid) {
      return false;
    } else {
      formKey.currentState!.save();
      return true;
    }
  }

  static String formatDate(
      {required DateTime date, String format = 'dd-MM-yyyy'}) {
    DateFormat dateFormat = DateFormat(format);
    String formattedDate = dateFormat.format(date);
    return formattedDate;
  }

  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  static void showCommonDialog(
      {required BuildContext context, required Widget widget}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(40),
          ),
          content: widget,
        );
      },
    );
  }

  // static String getImagePath(String imagePath) {
  //   return '${AppUrls.baseImageUrl}$imagePath';
  // }

  static void openBottomSheet(BuildContext context, Widget widget) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(14.sp),
        ),
      ),
      builder: (context) => widget,
      isDismissible: true,
    );
  }


  



  static String extractLastPartOfPath(String path) {
    // Find the last occurrence of "/hotel_pdfs/" or "/package_pdfs/".
    int hotelIndex = path.lastIndexOf("/hotel_pdfs/");
    int packageIndex = path.lastIndexOf("/package_pdfs/");

    int startIndex = -1;

    if (hotelIndex != -1) {
      startIndex = hotelIndex + "/hotel_pdfs/".length;
    } else if (packageIndex != -1) {
      startIndex = packageIndex + "/package_pdfs/".length;
    }

    // If neither is found, return an empty string or handle it as needed.
    if (startIndex == -1) {
      return ""; // Or throw an exception, return null, etc.
    }

    // Extract the substring from the start index to the end of the path.
    return path.substring(startIndex);
  }
}
