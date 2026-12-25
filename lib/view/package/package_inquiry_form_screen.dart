import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/cutome_form_textfeils.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_button.dart';
import 'package:irish_holiday/provider/package_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:provider/provider.dart';

class PackageInquiryScreen extends StatelessWidget {
  const PackageInquiryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<PackageInquiryProvider>(
        builder: (context, formProvider, child) {
          return Form(
            key: formProvider.packageFormKey,
            child: Column(
              children: [
                MainAppbar(title: "Package Inquiry"),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        10.sbh,
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Color.fromRGBO(39, 103, 89, 0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: [
                            "Domestic Package Inquiry",
                            "International Package Inquiry"
                          ].map((String category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            );
                          }).toList(),
                          onChanged: (value) {
                            formProvider.packageTypeController.text =
                                value ?? '';
                          },
                          hint: Text("Select Package Type"),
                          validator: (value) => value == null
                              ? 'Please select a package type'
                              : null,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                            labelText: "Package Name",
                            controller: formProvider.packageNameController,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter package name'
                                : null),
                        16.sbh,
                        CustomFormTextFields(
                            labelText: "Client Name",
                            controller: formProvider.clientNameController,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter client name'
                                : null),
                        16.sbh,
                        CustomFormTextFields(
                            keyboardType: TextInputType.number,
                            labelText: "No of guest",
                            maxLength: 3,
                            controller: formProvider.guestController,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter guest name'
                                : null),
                        16.sbh,
                        CustomFormTextFields(
                            labelText: "Destination",
                            controller: formProvider.destinationController,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter destination'
                                : null),
                        16.sbh,
                        CustomFormTextFields(
                            labelText: "City Name",
                            controller: formProvider.cityNameController,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter city name'
                                : null),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Meal Plan",
                          controller: formProvider.mealPlanController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                            labelText: "Accommodation",
                            controller: formProvider.accommodationController,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter accommodation details'
                                : null),
                        16.sbh,
                        CustomFormTextFields(
                            labelText: "Transportation",
                            controller: formProvider.transportationController,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter transportation details'
                                : null),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Inclusion",
                          controller: formProvider.inclusionController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Exclusion",
                          controller: formProvider.exclusionController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          labelText: "Day Wise Itinerary",
                          controller: formProvider.itineraryController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                            labelText: "Hotel Name",
                            controller: formProvider.hotelNameController,
                            validator: (value) => value!.isEmpty
                                ? 'Please enter hotel name'
                                : null),
                        16.sbh,
                        Row(
                          children: [
                            Expanded(
                              child: CustomFormTextFields(
                                suffixIcon: Icons.date_range_rounded,
                                labelText: "Check-In Date",
                                isReadOnly: true,
                                onTap: () async {
                                  DateTime? selectedDate = await formProvider
                                      .selectCheckInDate(context);
                                  if (selectedDate != null) {
                                    formProvider.checkInDateController.text =
                                        "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}";
                                    formProvider.selectedCheckInDate =
                                        selectedDate;
                                  }
                                },
                                controller: formProvider.checkInDateController,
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
                                      await formProvider.selectCheckOutDate(
                                          context,
                                          formProvider.selectedCheckInDate);
                                  if (selectedDate != null) {
                                    formProvider.checkOutDateController.text =
                                        "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}";
                                  }
                                },
                                controller: formProvider.checkOutDateController,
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
                          labelText: "Terms & Conditions",
                          controller: formProvider.termsController,
                        ),
                        16.sbh,
                        CustomFormTextFields(
                          onTap: () {
                            formProvider.checkPermissionsPhotos(context);
                          },
                          suffixIcon: Icons.cloud_upload_sharp,
                          labelText: "Add photos",
                          controller: null,
                          isReadOnly: true,
                          hintText: "Upload photo from here",
                        ),
                        16.sbh,
                        if (formProvider.images.isNotEmpty)
                          SizedBox(
                            child: GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                              ),
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: formProvider.images.length,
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
                                                formProvider.images[index]),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: GestureDetector(
                                        onTap: () =>
                                            formProvider.removeImage(index),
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
                          child: MainButton(
                            text: "Next",
                            onPressed: () {
                              if (formProvider.images.isEmpty) {
                                Services.snackBarError(
                                    context, "please Upload Image");
                              } else if (formProvider
                                      .packageFormKey.currentState!
                                      .validate() &&
                                  formProvider.images.isNotEmpty) {
                                Services.to(AppRoutes.packageInquiryDetailPage);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
