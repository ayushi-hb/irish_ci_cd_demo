import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:pinput/pinput.dart';

import '../values/text_styles.dart';

class MainOtpField extends StatelessWidget {
  final TextEditingController textEditingController;
  final PinTheme? pinTheme;
  final dynamic validator;
  final bool? enabled;

  const MainOtpField(
      {super.key,
      required this.textEditingController,
      this.pinTheme,
      this.validator,
      this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return Pinput(
      controller: textEditingController,
      errorText: null,
      length: 4,
      inputFormatters: [
        FilteringTextInputFormatter(RegExp(r'[0-9]'), allow: true),
      ],
      textInputAction: TextInputAction.done,
      keyboardType: TextInputType.number,
      enabled: enabled!,
      forceErrorState: true,
      animationCurve: Curves.linear,
      pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
      obscureText: true,
      validator: validator,
      disabledPinTheme: PinTheme(
        height: 40,
        width: 40,
        textStyle: AppTextStyles.textMBold(),
        decoration: BoxDecoration(
          color: AppColors.grey.withCustomOpacity(0.1),
          shape: BoxShape.rectangle,
          border: Border.all(
            color:AppColors.apppdarkGreenColor.withCustomOpacity(0.2),
          ),
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
      ),
      defaultPinTheme: pinTheme ??
          PinTheme(
        height: 40,
        width: 40,
            textStyle: AppTextStyles.textMBold(),
            decoration: BoxDecoration(
              color: AppColors.apppdarkGreenColor.withCustomOpacity(0.1),
              shape: BoxShape.rectangle,
              border: Border.all(
                color:   AppColors.apppdarkGreenColor.withCustomOpacity(0.2),
              ),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
          ),
    );
  }
}
