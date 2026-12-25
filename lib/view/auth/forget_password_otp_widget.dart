import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_button.dart';
import 'package:irish_holiday/custom_widget/main_otp.dart';
import 'package:irish_holiday/provider/auth_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/images.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:irish_holiday/values/validation.dart';
import 'package:provider/provider.dart';

class FrogetPasswordEmailOTPDialog extends StatelessWidget {
  final GlobalKey<FormState> forgrtPasswordOtpVerificationEmailFormKey =
      GlobalKey<FormState>();

  FrogetPasswordEmailOTPDialog({super.key});
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    authProvider.startEmailVerificationCountdown();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('OTP Verification',
                  maxLines: 2, style: AppTextStyles.textLBoldGreen()),
            ],
          ),
          34.sbh,
          Text(
            'Enter 4 digit email otp${authProvider.forgetEmailController.text}',
            style: AppTextStyles.textSGrey(),
            textAlign: TextAlign.center,
          ),
          26.sbh,
          Form(
            child: Consumer<AuthProvider>(
              builder: (context, data, child) => Column(
                children: [
                  MainOtpField(
                    textEditingController:
                        authProvider.forgetPasswordEmailOtpController,
                    validator: AppValidation.emailOtpValidation,
                    enabled: data.isResendEnabled ? false : true,
                  ),
                  28.sbh,
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: '${"Didn't receive code ? "} ',
                      style: AppTextStyles.textSGrey(),
                      children: [
                        TextSpan(
                          text: data.isResendEnabled ? 'resend otp' : '',
                          style: data.isResendEnabled
                              ? AppTextStyles.textSBold()
                              : AppTextStyles.textSGrey(),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              authProvider.forgetPasswordResendOtp(
                                  context: context);
                            },
                        ),
                        TextSpan(
                          text: !data.isResendEnabled
                              ? ' ${data.countdown} Second'
                              : '',
                          style: AppTextStyles.textS(),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Services.back();
                            },
                        ),
                      ],
                    ),
                  ),
                  21.sbh,
                  MainButton(
                    text: 'Verify',
                    onPressed: () async {
                      _validateField(context, authProvider);
                    },
                  ),
                  5.sbh,
                ],
              ),
            ),
          ),
          5.sbh,
        ],
      ),
    );
  }
}

void _validateField(BuildContext context, AuthProvider authProvider) {
  if (authProvider.forgetPasswordEmailOtpController.text.isEmpty) {
    Services.snackBarError(
      context,
      "Please enter OTP",
    );

    return;
  } else if (authProvider.forgetPasswordEmailOtpController.text
          .toString()
          .trim()
          .length <
      4) {
    Services.snackBarError(
      context,
      "OTP Must have 4 digits",
    );

    return;
  } else if (authProvider.forgetPasswordOtpId.toString() !=
      authProvider.forgetPasswordEmailOtpController.text) {
    debugPrint('API Otp ${authProvider.forgetPasswordOtpId.toString()}');
    debugPrint(
        'Local Otp ${authProvider.forgetPasswordEmailOtpController.text}');
    Services.snackBarError(
      context,
      "OTP does not match",
    );
  } else {
    Services.to(AppRoutes.newPasswordView);
    _verifyEmail(context, authProvider);
  }
}

void _verifyEmail(BuildContext context, AuthProvider authProvider) {
  if (Navigator.canPop(context)) {
    Navigator.pop(context);
  }

  Services.showCommonDialog(
    context: context,
    widget: Padding(
      padding: EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(AppImages.verifyShieldGif, height: 88.h, width: 88.w),
          28.sbh,
          Text(
            'Email Verified Successfully',
            style: AppTextStyles.textLBoldGreen(),
            textAlign: TextAlign.center,
          ),
          5.sbh,
        ],
      ),
    ),
  );

  Future.delayed(const Duration(seconds: 2), () {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
    Services.to(AppRoutes.newPasswordView);
  });
}
