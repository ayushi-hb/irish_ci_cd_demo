import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/values/colors.dart';

class MainImage extends StatelessWidget {
  final Widget child;

  const MainImage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.warmCream, AppColors.softGreen],
        ),
      ),
      child: child,
    );
  }
}
