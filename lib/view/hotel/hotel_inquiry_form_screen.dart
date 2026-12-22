import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/cutome_form_textfeils.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_button.dart';
import 'package:irish_holiday/provider/hotel_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:provider/provider.dart';

class HotelInquiryScreen extends StatelessWidget {
  const HotelInquiryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          MainAppbar(title: "Hotel Inquiry"),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.0.sp),
              child: Consumer<HotelInquiryProvider>(
                builder: (context, provider, child) {
                  return Form(
                    key: provider.hotelFormKey,
                    child: Column(
                      children: [
                        CustomFormTextFields(
                          labelText: "Client Name",
                          controller: provider.clientNameController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Client Name is required";
                            }
                            return null;
                          },
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Destination",
                          controller: provider.destinationController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Hotel Name",
                          controller: provider.hotelNameController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Name is required";
                            }
                            return null;
                          },
                        ),
                        16.sbh,
                        Row(
                          children: [
                            Expanded(
                              child: CustomFormTextFields(
                                suffixIcon: Icons.date_range_rounded,
                                labelText: "Check-In Date",
                                isReadOnly: true,
                                onTap: () async {
                                  DateTime? selectedDate =
                                      await provider.selectCheckInDate(context);
                                  if (selectedDate != null) {
                                    provider.checkInDateController.text =
                                        "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}";
                                    provider.selectedCheckInDate = selectedDate;
                                  }
                                },
                                controller: provider.checkInDateController,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Check-In Date is required";
                                  }
                                  return null;
                                },
                              ),
                            ),
                            20.sbw,
                            Expanded(
                              child: CustomFormTextFields(
                                suffixIcon: Icons.date_range_rounded,
                                labelText: "Check-Out Date",
                                isReadOnly: true,
                                onTap: () async {
                                  DateTime? selectedDate =
                                      await provider.selectCheckOutDate(context,
                                          provider.selectedCheckInDate);
                                  if (selectedDate != null) {
                                    provider.checkOutDateController.text =
                                        "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}";
                                  }
                                },
                                controller: provider.checkOutDateController,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Check-Out Date is required";
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "No. of Rooms",
                          controller: provider.roomsController,
                          maxLength: 3,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Number of Rooms is required";
                            }
                            if (int.tryParse(value) == null) {
                              return "Enter a valid number";
                            }
                            return null;
                          },
                        ),
                        16.sbh,
                        Row(
                          children: [
                            Expanded(
                              child: CustomFormTextFields(
                                labelText: "No. of Adults",
                                controller: provider.adultsController,
                                keyboardType: TextInputType.number,
                                maxLength: 3,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Number of Adults is required";
                                  }
                                  if (int.tryParse(value) == null) {
                                    return "Enter a valid number";
                                  }
                                  return null;
                                },
                              ),
                            ),
                            20.sbw,
                            Expanded(
                              child: CustomFormTextFields(
                                labelText: "No. of Children",
                                controller: provider.childrenController,
                                maxLength: 3,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "No. of Infants",
                          maxLength: 3,
                          controller: provider.infantsController,
                          keyboardType: TextInputType.number,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Meal Plan",
                          controller: provider.mealPlanController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Hotel Type",
                          controller: provider.hotelTypeController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Budget",
                          keyboardType: TextInputType.number,
                          controller: provider.budgetController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Budget is required";
                            }
                            return null;
                          },
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Rate per Couple",
                          maxLength: 7,
                          keyboardType: TextInputType.number,
                          controller: provider.rateperCoupleController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          onTap: () {
                            provider.checkPermissionsPhotos(context);
                          },
                          suffixIcon: Icons.cloud_upload_sharp,
                          labelText: "Add photos",
                          controller: null,
                          isReadOnly: true,
                          hintText: "Upload photo from here",
                        ),
                        16.sbh,
                        if (provider.images.isNotEmpty)
                          SizedBox(
                            child: GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                              ),
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: provider.images.length,
                              shrinkWrap: true,
                              itemBuilder: (BuildContext context, int index) {
                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        margin: EdgeInsets.all(8),
                                        width: 120.sp,
                                        height: 120.sp,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(20.sp),
                                          image: DecorationImage(
                                            image: FileImage(
                                                provider.images[index]),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: GestureDetector(
                                        onTap: () =>
                                            provider.removeImage(index),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.red,
                                          ),
                                          child: Icon(Icons.delete,
                                              color: Colors.white, size: 20.sp),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        30.sbh,
                        Center(
                          child: Consumer<HotelInquiryProvider>(
                            builder: (context, provider, child) {
                              return MainButton(
                                text: "Next",
                                onPressed: () {
                                  if (provider.images.isEmpty) {
                                    Services.snackBarError(
                                        context, "Please Upload Image");
                                  } else if (provider.hotelFormKey.currentState!
                                          .validate() &&
                                      provider.images.isNotEmpty) {
                                    Services.to(
                                        AppRoutes.hotelInquiryDetailPage);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
