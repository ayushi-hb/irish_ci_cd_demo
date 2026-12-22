import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_button.dart';
import 'package:irish_holiday/provider/package_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/values/app_urls.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/images.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:irish_holiday/view/package/package_pdfs_screen.dart';
import 'package:irish_holiday/view/package/package_photos_screen.dart';
import 'package:provider/provider.dart';

class PackageInquiryDetailScreen extends StatefulWidget {
  const PackageInquiryDetailScreen({super.key});

  @override
  State<PackageInquiryDetailScreen> createState() =>
      _PackageInquiryDetailScreenState();
}

class _PackageInquiryDetailScreenState
    extends State<PackageInquiryDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () {
        Provider.of<PackageInquiryProvider>(context, listen: false)
            .packageDetailData(context: context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body:
        Consumer<PackageInquiryProvider>(builder: (context, inquiry, child) {
      if (inquiry.isLoading || inquiry.packageDetailList.package == null) {
        return Center(child: CircularProgressIndicator());
      }
      return Column(
        children: [
          MainAppbar(title: "Package Inquiry Review"),
          Flexible(
            fit: FlexFit.loose,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    16.sbh,
                    Center(
                      child: Text(
                        inquiry.packageDetailList.package!.clientName
                            .toString(),
                        style: AppTextStyles.textLBoldGreen(),
                      ),
                    ),
                    12.sbh,
                    Text(
                      inquiry.packageDetailList.package!.packageType.toString(),
                      style: AppTextStyles.textSGrey(),
                    ),
                    12.sbh,
                    Text(
                      inquiry.packageDetailList.package!.packageName.toString(),
                      style: AppTextStyles.textLBoldGreen(),
                    ),
                    12.sbh,
                    Text(
                      inquiry.packageDetailList.package!.destination.toString(),
                      style: AppTextStyles.textSGrey(),
                    ),
                    16.sbh,
                    _buildInfoRow(
                      "City",
                      inquiry.packageDetailList.package!.cityName.toString(),
                    ),
                    _buildInfoRow(
                      "Hotel",
                      inquiry.packageDetailList.package!.hotelName.toString(),
                    ),
                    16.sbh,
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.apppLightGreenColor
                                  .withCustomOpacity(0.1),
                              AppColors.apppdarkGreenColor
                                  .withCustomOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15.sp)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildInfoColumn(
                            "Check-In",
                            inquiry.packageDetailList.package!.checkInDate
                                .toString(),
                          ),
                          _buildInfoColumn(
                            "Check-Out",
                            inquiry.packageDetailList.package!.checkOutDate
                                .toString(),
                          ),
                          _buildInfoColumn("Guests", "02"),
                        ],
                      ),
                    ),
                    22.sbh,
                    inquiry.packageDetailList.package!.mealPlan
                            .toString()
                            .isEmpty
                        ? SizedBox()
                        : _buildCardPlan(
                            "Meal Plan",
                            inquiry.packageDetailList.package!.mealPlan
                                .toString(),
                          ),
                    22.sbh,
                    _buildCardPlan(
                      "Accommodation",
                      inquiry.packageDetailList.package!.accommodation
                          .toString(),
                    ),
                    22.sbh,
                    _buildCardPlan(
                      "Transportation",
                      inquiry.packageDetailList.package!.transportation
                          .toString(),
                    ),
                    22.sbh,
                    inquiry.packageDetailList.package!.exclusion
                            .toString()
                            .isEmpty
                        ? SizedBox()
                        : _buildCardPlan(
                            "Exclusion",
                            inquiry.packageDetailList.package!.exclusion
                                .toString(),
                          ),
                    22.sbh,
                    inquiry.packageDetailList.package!.inclusion
                            .toString()
                            .isEmpty
                        ? SizedBox()
                        : _buildCardPlan(
                            "Inclusion",
                            inquiry.packageDetailList.package!.inclusion
                                .toString(),
                          ),
                    22.sbh,
                    inquiry.packageDetailList.package!.dayWiseItinerary
                            .toString()
                            .isEmpty
                        ? SizedBox()
                        : _buildCardPlan(
                            "Day Wise Itinerary",
                            inquiry.packageDetailList.package!.dayWiseItinerary
                                .toString(),
                          ),
                    22.sbh,
                    inquiry.packageDetailList.package!.termsConditions
                            .toString()
                            .isEmpty
                        ? SizedBox()
                        : _buildCardPlan(
                            "Terms & Conditions",
                            inquiry.packageDetailList.package!.termsConditions
                                .toString(),
                          ),
                    22.sbh,
                    Text(
                      "Photos:",
                      style: AppTextStyles.textMBold(),
                    ),
                    7.sbh,
                    _buildPhotoSection(inquiry, context),
                    60.sbh,
                    Center(
                      child: MainButton(
                        text: 'Next',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PackageDetailsPdfScreen(
                                urlPdf:
                                    inquiry.packageDetailList.pdfUrl.toString(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }));
  }

  Widget _buildCardPlan(String title, String texts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$title:", style: AppTextStyles.textMBold()),
        7.sbh,
        Container(
          decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.apppLightGreenColor.withCustomOpacity(0.1),
                  AppColors.apppdarkGreenColor.withCustomOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(30.sp)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$texts: ",
                  style: AppTextStyles.textSGrey(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            "$title: ",
            style: AppTextStyles.textSGrey(),
          ),
          Text(value, style: AppTextStyles.textSBold()),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String title, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 2, style: AppTextStyles.textMblack()),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.textS()),
        ],
      ),
    );
  }

  Widget _buildPhotoSection(
      PackageInquiryProvider provider, BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...provider.packageDetailList.package!.photos!
              .take(3)
              .map((photoUrl) {
            return Padding(
              padding: EdgeInsets.only(right: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 100,
                  height: 100,
                  child: CachedNetworkImage(
                    imageUrl: AppUrls.baseImageUrl + photoUrl.toString(),
                    fit: BoxFit.cover,
                    errorWidget: (context, error, stackTrace) =>
                        Image.asset(AppImages.logo),
                  ),
                ),
              ),
            );
          }).toList(),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AllPhotosPackagesScreen(
                    photos:
                        provider.packageDetailList.package!.photos!.toList(),
                  ),
                ),
              );
            },
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text("See All", style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
