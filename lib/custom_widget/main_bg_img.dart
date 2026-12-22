import 'package:flutter/cupertino.dart';
import 'package:irish_holiday/values/images.dart';

class MainImage extends StatelessWidget {
  final Widget child;

  const MainImage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(opacity: 0.6,
            image: AssetImage(AppImages.mainBgImage), fit: BoxFit.cover),
      ),
      child: child,
    );
  }
}