import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class LocalPdfService {
  static Future<String> createHotelPdf(Map<String, dynamic> inquiry) async {
    return _createPdf(
      title: 'Hotel Inquiry',
      fields: {
        'Client': inquiry['client_name'],
        'Hotel': inquiry['hotel_name'],
        'Destination': inquiry['destination'],
        'Check-in': inquiry['check_in_date'],
        'Check-out': inquiry['check_out_date'],
        'Rooms': inquiry['no_of_rooms'],
        'Adults': inquiry['no_of_adults'],
        'Children': inquiry['no_of_children'],
        'Infants': inquiry['no_of_infants'],
        'Meal plan': inquiry['meal_plan'],
        'Hotel type': inquiry['hotel_type'],
        'Budget': inquiry['budget'],
        'Rate per couple': inquiry['rate_per_couple'],
        'Photos attached': (inquiry['photos'] as List).length,
      },
      filePrefix: 'hotel',
    );
  }

  static Future<String> createPackagePdf(Map<String, dynamic> inquiry) async {
    return _createPdf(
      title: 'Package Inquiry',
      fields: {
        'Client': inquiry['client_name'],
        'Package': inquiry['package_name'],
        'Package type': inquiry['package_type'],
        'Destination': inquiry['destination'],
        'City': inquiry['city_name'],
        'Hotel': inquiry['hotel_name'],
        'Check-in': inquiry['check_in_date'],
        'Check-out': inquiry['check_out_date'],
        'Guests': inquiry['no_of_guests'],
        'Meal plan': inquiry['meal_plan'],
        'Accommodation': inquiry['accommodation'],
        'Transportation': inquiry['transportation'],
        'Inclusion': inquiry['inclusion'],
        'Exclusion': inquiry['exclusion'],
        'Day-wise itinerary': inquiry['day_wise_itinerary'],
        'Terms': inquiry['terms_conditions'],
        'Photos attached': (inquiry['photos'] as List).length,
      },
      filePrefix: 'package',
    );
  }

  static Future<String> _createPdf({
    required String title,
    required Map<String, dynamic> fields,
    required String filePrefix,
  }) async {
    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.green900,
            ),
          ),
          pw.SizedBox(height: 24),
          ...fields.entries.map(
            (entry) => pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 12),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    entry.key,
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green700,
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    entry.value?.toString().isEmpty == true
                        ? '-'
                        : entry.value?.toString() ?? '-',
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    final directory = await getApplicationDocumentsDirectory();
    final file = File(
      '${directory.path}/${filePrefix}_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    await file.writeAsBytes(await document.save());
    return file.path;
  }
}
