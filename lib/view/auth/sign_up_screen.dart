import 'package:flutter/gestures.dart';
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

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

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
                _buildSignUpForm(context, registerProvider),
              ],
            ),
          ),
        ),
      ),
      // bottomSheet: Padding(
      //   padding: const EdgeInsets.fromLTRB(8.0, 8, 8, 30),
      //   child: RichText(
      //     textAlign: TextAlign.center,
      //     text: TextSpan(
      //       text: 'By Continuing, you agree to our\n',
      //       style: AppTextStyles.textSGrey(),
      //       children: [
      //         TextSpan(
      //           text: 'Terms & Conditions',
      //           style: AppTextStyles.textSBold(),
      //           recognizer: TapGestureRecognizer()..onTap = () {},
      //         ),
      //         TextSpan(
      //           text: ' and ',
      //           style: AppTextStyles.textSGrey(),
      //         ),
      //         TextSpan(
      //           text: 'Privacy Policy',
      //           style: AppTextStyles.textSBold(),
      //           recognizer: TapGestureRecognizer()..onTap = () {},
      //         ),
      //       ],
      //     ),
      //   ),
      // ),
    );
  }

  Widget _buildSignUpForm(BuildContext context, AuthProvider authProvider) {
    final GlobalKey<FormState> signUpFormKey = GlobalKey<FormState>();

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
            borderRadius: BorderRadius.circular(80.sp),
          ),
          child: Padding(
            padding: EdgeInsets.only(left: 40.0, right: 40),
            child: Column(
              children: [
                20.sbh,
                Text("Sign up", style: AppTextStyles.textXLBoldGreen()),
                30.sbh,
                Form(
                  child: Column(
                    children: [
                      CustomTextField(
                        hintText: 'Enter Your Email',
                        validator: AppValidation.emailValidation,
                        controller: authProvider.signUpEmailController,
                      ),
                      20.sbh,
                      if (authProvider.isverify)
                        _buildPasswordForm(context, authProvider),
                    ],
                  ),
                ),
                30.sbh,
                MainButton(
                  onPressed: () async {
                    authProvider.isverify
                        ? _validatePasswordFields(authProvider, context)
                        : _validateFields(authProvider, context);
                  },
                  text: authProvider.isverify ? 'Sign up' : 'Verify',
                ),
                _buildSignInOption(context, authProvider),
                10.sbh,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignInOption(BuildContext context, AuthProvider authProvider) {
    return TextButton(
      onPressed: () {
        authProvider.clearAll();
        Services.to(AppRoutes.loginPage);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Already have an account ?",
            style: AppTextStyles.textSGrey(),
          ),
          Text(
            " Sign In",
            style: AppTextStyles.textSBold(),
          )
        ],
      ),
    );
  }

  Widget _buildPasswordForm(BuildContext context, AuthProvider authProvider) {
    return Column(
      children: [
        CustomTextField(
          hintText: 'Enter new Password',
          isPassword: true,
          validator: AppValidation.passwordValidation,
          controller: authProvider.signUpNewPasswordController,
        ),
        20.sbh,
        CustomTextField(
          isPassword: true,
          validator: AppValidation.confirmPasswordValidation,
          hintText: 'Enter Confirm Password',
          controller: authProvider.signUpConfirmPasswordController,
        ),
        20.sbh,
      ],
    );
  }

  void _validateFields(AuthProvider authProvider, BuildContext context) {
    if (authProvider.signUpEmailController.text.isEmpty) {
      Services.snackBarError(
        context,
        "Please enter email",
      );

      return;
    } else {
      if (!authProvider.isverify) {
        authProvider.createUser(context: context);
        return;
      } else {
        authProvider.signUp(context: context);
        return;
      }
    }
  }

  void _validatePasswordFields(
      AuthProvider authProvider, BuildContext context) {
    if (authProvider.signUpNewPasswordController.text.isEmpty &&
        authProvider.signUpConfirmPasswordController.text.isEmpty) {
      Services.snackBarError(
        context,
        "please enter password",
      );
    } else if (authProvider.signUpNewPasswordController.text !=
        authProvider.signUpConfirmPasswordController.text) {
      Services.snackBarError(
        context,
        "Password does not match",
      );
    } else {
      if (!authProvider.isverify) {
        authProvider.createUser(context: context);
        return;
      } else {
        authProvider.signUp(context: context);
        return;
      }
    }
  }
}
