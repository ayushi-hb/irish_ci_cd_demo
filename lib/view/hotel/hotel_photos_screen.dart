import 'dart:io';
import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/values/images.dart';

class AllPhotosHotelScreen extends StatelessWidget {
  final List<String> photos;

  const AllPhotosHotelScreen({Key? key, required this.photos})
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
                        child: Image.file(
                          File(photos[index]),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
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
