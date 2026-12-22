import 'package:flutter/cupertino.dart';
import 'package:validatorless/validatorless.dart';

import 'app_messages.dart';

class AppValidation {









  static FormFieldValidator<String> emailValidation =
      Validatorless.email(AppMessages.emailValidationMessage);

  static FormFieldValidator passwordValidation =
      Validatorless.required(AppMessages.userPasswordValidationMessage);

  static FormFieldValidator confirmPasswordValidation =
      Validatorless.required(AppMessages.confirmPasswordValidationMessage);

  


  static FormFieldValidator emailOtpValidation =
      Validatorless.required(AppMessages.emailOtpVerification);





     
}
