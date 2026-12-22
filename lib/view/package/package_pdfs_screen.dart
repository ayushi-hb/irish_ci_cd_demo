import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/custom_widget/main_button.dart';
import 'package:irish_holiday/provider/package_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:provider/provider.dart';

class PackageDetailsPdfScreen extends StatelessWidget {
  final String urlPdf;

  const PackageDetailsPdfScreen({Key? key, required this.urlPdf})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: MainImage(
          child: Column(
            children: [
              MainAppbar(
                title: "Package Pdf",
                isBackButton: false,
              ),
              Consumer<PackageInquiryProvider>(
                  builder: (context, provider, child) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPdfCard(provider, context),
                        60.sbh,
                        Center(
                          child: MainButton(
                              text: "Done",
                              onPressed: () {
                                provider.deletePackagePdf(context);
                              }),
                        )
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPdfCard(PackageInquiryProvider provider, BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade300, blurRadius: 6, spreadRadius: 2),
        ],
      ),
      child: InkWell(
        onTap: provider.isDownloading
            ? null
            : () {
                provider.checkPermissionsDownloadFile(
                    context, urlPdf.toString());
              },
        child: Row(
          children: [
            Icon(Icons.picture_as_pdf, color: Colors.red, size: 40.sp),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                Services.extractLastPartOfPath(urlPdf.toString()),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            provider.isDownloading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(Icons.download, color: AppColors.apppdarkGreenColor),
          ],
        ),
      ),
    );
  }
}
