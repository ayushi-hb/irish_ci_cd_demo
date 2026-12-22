import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/values/text_styles.dart';

import '../values/colors.dart';

class MainButton extends StatelessWidget {
    final String text;
  final VoidCallback onPressed;
  
  const MainButton({Key? key, required this.text, required this.onPressed})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        fixedSize: Size(220.sp, 50.sp),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.sp),
        ),
        backgroundColor: AppColors.apppdarkGreenColor,
      ),
      onPressed: onPressed,
      child: Text(
        text,
        style: AppTextStyles.textMWhite(),
      ),
    );
  }
}
