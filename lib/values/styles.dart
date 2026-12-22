import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:irish_holiday/utils/extensions.dart';


import 'colors.dart';

class AppStyles {
  static double paddingSmall = 12.sp;
  static double paddingMedium = 14.sp;
  static double paddingLarge = 16.sp;
  static double paddingExtraLarge = 18.sp;

  static double radiusSmall = 12.sp;
  static double radiusMedium = 14.sp;
  static double radiusLarge = 16.sp;
  static double radiusExtraLarge = 18.sp;

  static BorderRadius borderRadiusSmall = BorderRadius.circular(12.sp);
  static BorderRadius borderRadiusMedium = BorderRadius.circular(14.sp);
  static BorderRadius borderRadiusLarge = BorderRadius.circular(16.sp);
  static BorderRadius borderRadiusExtraLarge = BorderRadius.circular(18.sp);

  

  static ThemeData lightTheme(BuildContext context) => ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: AppColors.apppdarkGreenColor,
          secondary: AppColors.apppLightGreenColor,
          surface: Colors.white,
          onPrimary: Colors.white,
          onSecondary: Colors.black,
          onSurface: Colors.black,
          error: Colors.red,
          onError: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.montserratAlternatesTextTheme(),
        fontFamily:  GoogleFonts.montserratAlternates().fontFamily,
        useMaterial3: true,
      );


}
