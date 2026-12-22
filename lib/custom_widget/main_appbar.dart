import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/images.dart';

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
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
    
          image: DecorationImage(
            image: AssetImage(AppImages.topBarImage), fit: BoxFit.cover,opacity: 0.9),
    
      ),
      child: Padding(
        padding:  EdgeInsets.only(top: 40),
        child: Row(
          children: [
            Padding(
              padding:  EdgeInsets.only(left: 20),
              child: isBackButton ?  GestureDetector(
      child: Icon(
        Icons.arrow_back,
        color: AppColors.white,
      ),
      onTap: () {
        Services.back();
      },
    ) :  Text(""),
            ),
            Expanded(
              child: Center(
                child: Text(
                  title,
                  maxLines: 2,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textMWhite(),
                ),
              ),
            ),
          
          ],
        ),
      ),
    );
  }
}
