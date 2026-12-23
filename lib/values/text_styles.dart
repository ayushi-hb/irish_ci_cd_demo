import 'package:flutter/cupertino.dart';
import 'package:irish_holiday/utils/extensions.dart';

import 'colors.dart';

class AppTextStyles {
  static final double _fontSizeS = 13;
  static final double _fontSIzeM = 16;
  static final double _fontSIzeML = 18.sp;

  static final double _fontSizeL = 20.sp;
  static final double _fontSIzeXL = 28.sp;

  static TextStyle textS() => TextStyle(
        fontSize: _fontSizeS,
        color: AppColors.apppdarkGreenColor,
      );

  static TextStyle textM() => TextStyle(
        fontSize: _fontSIzeM,
        color: AppColors.apppdarkGreenColor,
      );
  static TextStyle textMBold() => TextStyle(
        fontSize: _fontSIzeM,
        fontWeight: FontWeight.w600,
        color: AppColors.apppdarkGreenColor,
      );
  static TextStyle textMbold() => TextStyle(
        fontSize: _fontSIzeM,
        fontWeight: FontWeight.w700,
        color: AppColors.apppdarkGreenColor,
      );
  static TextStyle textSSemiBold() => TextStyle(
        fontSize: _fontSizeS,
        fontWeight: FontWeight.w600,
        color: AppColors.apppdarkGreenColor,
      );

  static TextStyle textSBold() => TextStyle(
        fontSize: _fontSizeS,
        fontWeight: FontWeight.w600,
        color: AppColors.apppdarkGreenColor,
      );
  static TextStyle textMWhite() => TextStyle(
        fontSize: _fontSIzeML,
        color: AppColors.white,
        fontWeight: FontWeight.w600,
      );
  static TextStyle textSGrey() => TextStyle(
        fontSize: _fontSizeS,
        fontWeight: FontWeight.w400,
        color: AppColors.blackGrey,
      );

  static TextStyle textMGrey() => TextStyle(
        fontSize: _fontSIzeM,
        fontWeight: FontWeight.w400,
        color: AppColors.blackGrey,
      );

  static TextStyle textLBoldGreen() => TextStyle(
        fontSize: _fontSizeL,
        fontWeight: FontWeight.w600,
        color: AppColors.apppdarkGreenColor,
      );

  static TextStyle textXLBoldGreen() => TextStyle(
        fontSize: _fontSIzeXL,
        fontWeight: FontWeight.w700,
        color: AppColors.apppdarkGreenColor,
      );

  static TextStyle textMblack() => TextStyle(
        fontSize: _fontSizeS,
        color: AppColors.black,
        fontWeight: FontWeight.w600,
      );
}
