import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/provider/hotel_provider.dart';
import 'package:irish_holiday/provider/package_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/images.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: MainImage(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    height: 500.sp,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(AppImages.homeImage),
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),

                  //       ClipPath(
                  //   clipper: CustomClipPath(),
                  //   child: Container(
                  //     height: 780.sp,
                  //     decoration:  BoxDecoration(
                  //       image: DecorationImage(

                  //         image: AssetImage(AppImages.homeImage),
                  //         fit: BoxFit.fill,
                  //       ),
                  //     ),
                  //   ),
                  // ),

                  Positioned(
                      top: 40,
                      left: 300,
                      right: 20,
                      child: InkWell(
                          onTap: () {
                            _logoutPopUp(context);
                          },
                          child: Image.asset(AppImages.logoutImage,
                              height: 30.sp, width: 30.sp))),

                  Positioned(
                    top: 190,
                    left: 30,
                    right: 30,
                    child: Text(
                      '"Leque porro quisquam est qui dolorem consectetur, adipisci velit..."',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
50.sbh,           Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "View and Manage:",
                  style: AppTextStyles.textMbold(),
                ),
              ),
              10.sbh,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    InkWell(
                        onTap: () {
                          Provider.of<HotelInquiryProvider>(context,
                                  listen: false)
                              .clearAll();

                          Services.to(AppRoutes.hotelInquiryPage);
                        },
                        child: CategoryCard(
                            title: "Hotels", image: AppImages.homeImage)),
                    InkWell(
                        onTap: () {                               Provider.of<PackageInquiryProvider>(context, listen: false). clearAll();

                          Services.to(AppRoutes.packageInquiryPage);
                        },
                        child: CategoryCard(
                            title: "Packages", image: AppImages.homeImage)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget CategoryCard({required String title, required String image}) {
  return Container(
    width: 160,
    height: 100,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
    ),
    child: Center(
      child: Text(
        title,
        style: AppTextStyles.textMWhite(),
      ),
    ),
  );
}

void _logoutPopUp(BuildContext context) {
  Services.showCommonDialog(
    context: context,
    widget: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Are you sure you want to log out?",
            style: TextStyle(
              color: AppColors.apppdarkGreenColor,
              fontSize: 16.sp,
            ),
          ),
          28.sbh,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () {
                  Services.back();
                },
                child: Text(
                  "Cancel",
                  style: AppTextStyles.textMblack(),
                ),
              ),
              TextButton(
                onPressed: () async {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  prefs.clear();
                  if (context.mounted) {
                    Services.to(AppRoutes.splashPage);
                  }
                },
                child: Text(
                  "Yes",
                  style: TextStyle(
                    color: AppColors.apppdarkGreenColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    ),
  );
}
