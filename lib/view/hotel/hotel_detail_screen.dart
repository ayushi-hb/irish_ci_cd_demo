import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_button.dart';
import 'package:irish_holiday/provider/hotel_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/values/app_urls.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/images.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:irish_holiday/view/hotel/hotel_pdfs_screen.dart';
import 'package:irish_holiday/view/hotel/hotel_photos_screen.dart';
import 'package:provider/provider.dart';

class HotelInquiryDetailScreen extends StatefulWidget {
  const HotelInquiryDetailScreen({Key? key}) : super(key: key);

  @override
  State<HotelInquiryDetailScreen> createState() =>
      _HotelInquiryDetailScreenState();
}

class _HotelInquiryDetailScreenState extends State<HotelInquiryDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<HotelInquiryProvider>(context, listen: false)
          .hotelDetailData(context: context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<HotelInquiryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading || provider.hotelDetailList.hotel == null) {
            return Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              MainAppbar(title: "Hotel Inquiry Review"),
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      10.sbh,
                      Center(
                        child: Text(
                          provider.hotelDetailList.hotel!.clientName.toString(),
                          style: AppTextStyles.textLBoldGreen(),
                        ),
                      ),
                      12.sbh,
                      Text(
                        provider.hotelDetailList.hotel!.destination.toString(),
                        style: AppTextStyles.textSGrey(),
                      ),
                      20.sbh,
                      _buildInfoRow(
                        "Hotel Name",
                        provider.hotelDetailList.hotel!.hotelName.toString(),
                      ),
                      provider.hotelDetailList.hotel!.hotelType
                              .toString()
                              .isEmpty
                          ? SizedBox()
                          : _buildInfoRow(
                              "Hotel Type",
                              provider.hotelDetailList.hotel!.hotelType
                                  .toString(),
                            ),
                      22.sbh,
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
                              provider.hotelDetailList.hotel!.checkInDate
                                  .toString(),
                            ),
                            _buildInfoColumn(
                              "Check-Out",
                              provider.hotelDetailList.hotel!.checkOutDate
                                  .toString(),
                            ),
                            _buildInfoColumn(
                              "Rooms",
                              provider.hotelDetailList.hotel!.noOfRooms
                                  .toString(),
                            ),
                          ],
                        ),
                      ),
                      22.sbh,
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildInfoColumn(
                              "Adult",
                              provider.hotelDetailList.hotel!.noOfAdults
                                  .toString(),
                            ),
                            provider.hotelDetailList.hotel!.noOfChildren
                                    .toString()
                                    .isEmpty
                                ? SizedBox()
                                : _buildInfoColumn(
                                    "Childrens",
                                    provider.hotelDetailList.hotel!.noOfChildren
                                        .toString(),
                                  ),
                            provider.hotelDetailList.hotel!.noOfInfants
                                    .toString()
                                    .isEmpty
                                ? SizedBox()
                                : _buildInfoColumn(
                                    "Infant",
                                    provider.hotelDetailList.hotel!.noOfInfants
                                        .toString(),
                                  ),
                          ],
                        ),
                      ),
                      22.sbh,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildInfoRow(
                            "Budget",
                            provider.hotelDetailList.hotel!.budget.toString(),
                          ),
                          provider.hotelDetailList.hotel!.ratePerCouple
                                  .toString()
                                  .isEmpty
                              ? SizedBox()
                              : _buildInfoRow(
                                  "Rate Per Couple",
                                  provider.hotelDetailList.hotel!.ratePerCouple
                                      .toString(),
                                ),
                        ],
                      ),
                      22.sbh,
                      provider.hotelDetailList.hotel!.mealPlan
                              .toString()
                              .isEmpty
                          ? SizedBox()
                          : Column(
                              children: [
                                Text(
                                  "Meal Plan",
                                  style: AppTextStyles.textMBold(),
                                ),
                                7.sbh,
                                _buildMealPlan(provider)
                              ],
                            ),
                      22.sbh,
                      Text(
                        "Photos:",
                        style: AppTextStyles.textMBold(),
                      ),
                      7.sbh,
                      _buildPhotoSection(provider, context),
                      60.sbh,
                      Center(
                        child: MainButton(
                          text: 'Next',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HotelDetailsPdfScreen(
                                  urlPdf: provider.hotelDetailList.pdfUrl
                                      .toString(),
                                ),
                              ),
                            );
                            // Services.to(AppRoutes.hotelInquiryDetailPdfPage);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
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

  Widget _buildMealPlan(HotelInquiryProvider provider) {
    return Container(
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
              style: AppTextStyles.textSGrey(),
              provider.hotelDetailList.hotel!.mealPlan.toString(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection(
      HotelInquiryProvider provider, BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ...provider.hotelDetailList.hotel!.photos!.take(3).map((photoUrl) {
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
                  builder: (context) => AllPhotosHotelScreen(
                    photos: provider.hotelDetailList.hotel!.photos!.toList(),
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
