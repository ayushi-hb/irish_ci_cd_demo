import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';

class CustomFormTextFields extends StatefulWidget {
  final String labelText;
  final String? hintText;
  final Function()? onTap;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool isPassword;
  final bool isReadOnly;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final String? Function(String?)? validator;
  final int? maxLength;

    const CustomFormTextFields(
      {super.key,
      required this.labelText,
      this.onTap,
      this.hintText,
      this.controller,
      this.keyboardType = TextInputType.text,
      this.isPassword = false,
      this.prefixIcon,
      this.isReadOnly = false,
      this.validator,
      this.suffixIcon,
      this.maxLength});

  @override
  _CustomFormTextFieldsState createState() => _CustomFormTextFieldsState();
}

class _CustomFormTextFieldsState extends State<CustomFormTextFields> {
  final bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.labelText,
          style: AppTextStyles.textSGrey(),
        ),
        8.sbh,
        TextFormField(
          onTap: widget.onTap,
                          style: AppTextStyles.textM(),

          readOnly: widget.isReadOnly,
          maxLines: 10,
          minLines: 1,
          maxLength: widget.maxLength,
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: widget.isPassword ? _obscureText : false,
          validator: widget.validator,
          
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: AppTextStyles.textSGrey(),
            counterText: '',
            prefixIcon:
                widget.prefixIcon != null ? Icon(widget.prefixIcon) : null,
            suffixIcon: widget.suffixIcon != null
                ? IconButton(
                    onPressed: widget.onTap,
                    icon: Icon(
                      widget.suffixIcon,
                      color: AppColors.apppdarkGreenColor,
                    ),
                  )
                : null,
            filled: true,
            fillColor: Color.fromRGBO(39, 103, 89, 0.1),
            contentPadding:
                EdgeInsets.symmetric(vertical: 16.sp, horizontal: 16.sp),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.sp),
              borderSide: BorderSide(
                  color: Color.fromRGBO(39, 103, 89, 0.5), width: 0.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.sp),
              borderSide: BorderSide(
                  color: Color.fromRGBO(39, 103, 89, 0.5), width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.sp),
              borderSide: BorderSide(
                  color: Color.fromRGBO(39, 103, 89, 0.5), width: 1.0),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.sp),
              borderSide: BorderSide(
                  color: Color.fromRGBO(39, 103, 89, 0.5), width: 1.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.sp),
              borderSide:
                  BorderSide(color: Color.fromRGBO(39, 103, 89, 0.5), width: 1),
            ),
          ),
        ),
      ],
    );
  }
}
