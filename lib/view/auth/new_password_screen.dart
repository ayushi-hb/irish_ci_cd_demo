import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/custom_widget/main_button.dart';
import 'package:irish_holiday/custom_widget/main_textfeils.dart';
import 'package:irish_holiday/provider/auth_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/images.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:irish_holiday/values/validation.dart';
import 'package:provider/provider.dart';

class NewPasswordScreen extends StatelessWidget {
  final GlobalKey<FormState> forgrtPasswordFormKey = GlobalKey<FormState>();

  NewPasswordScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Consumer<AuthProvider>(
        builder: (context, registerProvider, child) => MainImage(
            child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(AppImages.logo, height: 100),
              60.sbh,
              _buildLoginForm(context, registerProvider),
            ],
          ),
        )),
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context, AuthProvider authProvider) {
    return Column(
      children: [
        Container(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.apppLightGreenColor.withCustomOpacity(0.1),
                    AppColors.apppdarkGreenColor.withCustomOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(80.sp)),
            child: Padding(
              padding: EdgeInsets.only(left: 40.0, right: 40),
              child: Column(children: [
                20.sbh,
                Text("Reset Password", style: AppTextStyles.textXLBoldGreen()),
                30.sbh,
                Column(
                  children: [_buildPasswordForm(context, authProvider)],
                ),
                30.sbh,
                MainButton(
                  onPressed: () async {
                    _validateFields(context, authProvider);
                  },
                  text: 'Reset',
                ),
                _buildSignInOption(context, authProvider),
                10.sbh,
              ]),
            )),
      ],
    );
  }

  Widget _buildSignInOption(BuildContext context, AuthProvider authProvider) {
    return TextButton(
      onPressed: () {
        authProvider.clearAll();
        Services.to(AppRoutes.signUpPage);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Don't have an account?",
            style: AppTextStyles.textSGrey(),
          ),
          Text(
            "Sign Up",
            style: AppTextStyles.textSBold(),
          )
        ],
      ),
    );
  }

  Widget _buildPasswordForm(BuildContext context, AuthProvider authProvider) {
    return Form(
      child: Column(children: [
        CustomTextField(
          hintText: 'Enter new Password',
          isPassword: true,
          validator: AppValidation.passwordValidation,
          controller: authProvider.forgetNewPasswordController,
        ),
        20.sbh,
        CustomTextField(
          isPassword: true,
          hintText: 'Enter Confirm Password',
          validator: AppValidation.confirmPasswordValidation,
          controller: authProvider.forgetConfirmPasswordController,
        ),
        20.sbh,
      ]),
    );
  }

  void _validateFields(BuildContext context, AuthProvider authprovider) {
    final password = authprovider.forgetNewPasswordController.value.text.trim();
    final confirmPassword =
        authprovider.forgetConfirmPasswordController.value.text.trim();

    if (password.isEmpty) {
      return Services.snackBarError(context, 'Password is required.');
    }
    if (confirmPassword.isEmpty) {
      return Services.snackBarError(context, 'Confirm password is required.');
    }
    if (password != confirmPassword) {
      return Services.snackBarError(context, 'Passwords do not match.');
    } else {
      authprovider.resetPassword(context: context);
    }
  }
}
