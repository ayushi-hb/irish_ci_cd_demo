import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/values/text_styles.dart';

import '../values/colors.dart';

class MainButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const MainButton({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        fixedSize: Size(220.sp, 54.sp),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18.sp),
        ),
        backgroundColor: AppColors.apppdarkGreenColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      onPressed: onPressed,
      child: Text(
        text,
        style: AppTextStyles.textMWhite(),
      ),
    );
  }
}
