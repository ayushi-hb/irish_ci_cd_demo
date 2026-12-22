import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:irish_holiday/utils/extensions.dart';

import 'colors.dart';

class AppTextStyles {
  static final double _fontSizeS = 13;
  static final double _fontSIzeM = 16;
    static final double _fontSIzeML = 18.sp;

  static final double _fontSizeL = 20.sp;
  static final double _fontSIzeXL = 28.sp;

  static TextStyle textS() => GoogleFonts.montserratAlternates(
        fontSize: _fontSizeS,
        color: AppColors.apppdarkGreenColor,
      );

  static TextStyle textM() => GoogleFonts.montserratAlternates(
        fontSize: _fontSIzeM,
        color: AppColors.apppdarkGreenColor,
      );
  static TextStyle textMBold() => GoogleFonts.montserratAlternates(
        fontSize: _fontSIzeM,
        fontWeight:FontWeight.w600,
        color: AppColors.apppdarkGreenColor,
      );
        static TextStyle textMbold() => GoogleFonts.montserratAlternates(
        fontSize: _fontSIzeM,
                fontWeight: FontWeight.w700,

        color: AppColors.apppdarkGreenColor,
      );
  static TextStyle textSSemiBold() => GoogleFonts.montserratAlternates(
        fontSize: _fontSizeS,
        fontWeight: FontWeight.w600,
        color: AppColors.apppdarkGreenColor,
      );

  static TextStyle textSBold() => GoogleFonts.montserratAlternates(
        fontSize: _fontSizeS,
        fontWeight: FontWeight.w600,
        color: AppColors.apppdarkGreenColor,
); 
  static TextStyle textMWhite() =>GoogleFonts.montserratAlternates(
        fontSize: _fontSIzeML,
        color: AppColors.white,
        fontWeight: FontWeight.w600,
);  
  static TextStyle textSGrey() =>  GoogleFonts.montserratAlternates(
         fontSize: _fontSizeS,
        fontWeight: FontWeight.w400,
        color: AppColors.blackGrey,
); 


  static TextStyle textMGrey() => GoogleFonts.montserratAlternates(
        fontSize: _fontSIzeM,
        fontWeight: FontWeight.w400,
        color: AppColors.blackGrey,
); 


  static TextStyle textLBoldGreen() =>  GoogleFonts.montserratAlternates(
 fontSize: _fontSizeL,
        fontWeight: FontWeight.w600,
        color: AppColors.apppdarkGreenColor,
); 


  static TextStyle textXLBoldGreen() => GoogleFonts.montserratAlternates(
  fontSize: _fontSIzeXL,
  fontWeight: FontWeight.w700,
  color: AppColors.apppdarkGreenColor,
);

  static TextStyle textMblack() =>
  GoogleFonts.montserratAlternates(
   fontSize: _fontSizeS,
        color: AppColors.black,
        fontWeight: FontWeight.w600,
); 
}