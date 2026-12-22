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

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Consumer<AuthProvider>(
        builder: (context, loginProvider, child) => MainImage(
            child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                60.sbh,
                Image.asset(AppImages.logo, height: 100),
                60.sbh,
                _buildLoginForm(context, loginProvider),
                180.sbh,
              ],
            ),
          ),
        )),
      ),
      // bottomSheet: Padding(
      //     padding: const EdgeInsets.fromLTRB(8.0, 8, 8, 30),
      //     child: RichText(
      //       textAlign: TextAlign.center,
      //       text: TextSpan(
      //         text: 'By Continuing, you agree to our\n',
      //         style: AppTextStyles.textSGrey(),
      //         children: [
      //           TextSpan(
      //             text: 'Terms & Conditions',
      //             style: AppTextStyles.textSBold(),
      //             recognizer: TapGestureRecognizer()..onTap = () {},
      //           ),
      //           TextSpan(
      //             text: ' and ',
      //             style: AppTextStyles.textSGrey(),
      //           ),
      //           TextSpan(
      //             text: 'Privacy Policy',
      //             style: AppTextStyles.textSBold(),
      //             recognizer: TapGestureRecognizer()..onTap = () {},
      //           ),
      //         ],
      //       ),
      //     ),
      //   ),
    );
  }

  Widget _buildLoginForm(BuildContext context, AuthProvider authProvider) {
    final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) => Column(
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
                  Text("Sign In", style: AppTextStyles.textXLBoldGreen()),
                  20.sbh,
                  Form(
                      child: Column(
                    children: [
                      CustomTextField(
                        hintText: 'Enter Your Email',
                        validator: AppValidation.emailValidation,
                        controller: authProvider.loginEmailController,
                      ),
                      20.sbh,
                      CustomTextField(
                        isPassword: true,
                        hintText: 'Enter Your Password',
                        validator: AppValidation.passwordValidation,
                        controller: authProvider.loginPasswordController,
                      ),
                    ],
                  )),
                  4.sbh,
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      child: Text(
                        "Forgot Password?",
                        style: AppTextStyles.textS(),
                      ),
                      onTap: () {
                        authProvider.forgetEmailController.clear();
                        Services.to(AppRoutes.forgetPasswordView);
                      },
                    ),
                  ),
                  20.sbh,
                  MainButton(
                    onPressed: () async {_validateFields(authProvider,context);},
                    text: 'Sign In ',
                  ),
                  10.sbh,
                  _buildSignupOption(context,authProvider),
                  10.sbh,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignupOption(BuildContext context,AuthProvider authProvider) {
    return TextButton(
      onPressed: () {authProvider.clearAll(); Services.to(AppRoutes.signUpPage);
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



   void _validateFields(AuthProvider authProvider,BuildContext context) {
    
    
     if (authProvider.loginEmailController.text.isEmpty) {
        Services.snackBarError(context,   "Please enter email",);
    
      return;
    }   else if (authProvider.loginPasswordController.text.isEmpty) {
    
    Services.snackBarError(
      context,
      "please enter password",
    );
  }  else {    authProvider.login(context: context);

    }
    
 
 

   }
}
