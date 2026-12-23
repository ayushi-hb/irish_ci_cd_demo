import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/colors.dart';

import '../values/text_styles.dart';

class MainAppbar extends StatelessWidget {
  final String title;
  final bool isBackButton;
  final Widget trailing;

  const MainAppbar({
    super.key,
    required this.title,
    this.isBackButton = true,
    this.trailing = const SizedBox(),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ink, AppColors.apppdarkGreenColor],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
          child: Row(
            children: [
              if (isBackButton)
                IconButton(
                  onPressed: Services.back,
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: AppColors.white,
                  tooltip: 'Back',
                )
              else
                const SizedBox(width: 48),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.textMWhite(),
                ),
              ),
              SizedBox(width: 48, child: trailing),
            ],
          ),
        ),
      ),
    );
  }
}
