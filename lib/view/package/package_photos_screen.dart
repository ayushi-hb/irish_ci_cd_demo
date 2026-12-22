import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/values/app_urls.dart';
import 'package:irish_holiday/values/images.dart';

class AllPhotosPackagesScreen extends StatelessWidget {
  final List<String> photos;

  const AllPhotosPackagesScreen({Key? key, required this.photos})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          MainAppbar(title: "Photos"),
          Expanded(
            child: MainImage(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: GridView.builder(
                  itemCount: photos.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 200,
                        height: 200,
                        child: CachedNetworkImage(
                          imageUrl: AppUrls.baseImageUrl + photos[index],
                          fit: BoxFit.cover,
                          errorWidget: (context, error, stackTrace) =>
                              Image.asset(AppImages.logo),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
