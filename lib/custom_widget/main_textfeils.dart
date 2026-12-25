import 'package:flutter/material.dart';
import 'package:irish_holiday/provider/password_visibility_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:provider/provider.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool isPassword;
  final IconData? prefixIcon;
  final String? Function(String?)? validator;

  const CustomTextField({
    Key? key,
    required this.hintText,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.prefixIcon,
    this.validator,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!isPassword) {
      return _buildField();
    }
    return ChangeNotifierProvider(
      create: (_) => PasswordVisibilityProvider(),
      child: Consumer<PasswordVisibilityProvider>(
        builder: (_, visibility, __) => _buildField(visibility),
      ),
    );
  }

  Widget _buildField([PasswordVisibilityProvider? visibility]) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: visibility?.obscured ?? false,
      validator: validator,
      style: AppTextStyles.textM(),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.textSGrey(),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: visibility != null
            ? IconButton(
                icon: Icon(
                  visibility.obscured ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.apppdarkGreenColor,
                  size: 20.sp,
                ),
                onPressed: visibility.toggle,
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.sp),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.sp),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.sp),
          borderSide:
              const BorderSide(color: AppColors.apppdarkGreenColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.sp),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.sp),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
    );
  }
}
