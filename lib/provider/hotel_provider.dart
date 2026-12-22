import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:irish_holiday/model/hotel_detail_model.dart';
import 'package:irish_holiday/network/network_api_services.dart';
import 'package:irish_holiday/repos/hotel_repo.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/app_urls.dart';
import 'package:open_filex/open_filex.dart';
import 'package:permission_handler/permission_handler.dart';

class HotelInquiryProvider extends ChangeNotifier {
  final TextEditingController clientNameController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();
  final TextEditingController hotelNameController = TextEditingController();
  final TextEditingController checkInDateController = TextEditingController();
  final TextEditingController checkOutDateController = TextEditingController();
  final TextEditingController roomsController = TextEditingController();
  final TextEditingController adultsController = TextEditingController();
  final TextEditingController childrenController = TextEditingController();
  final TextEditingController infantsController = TextEditingController();
  final TextEditingController mealPlanController = TextEditingController();
  final TextEditingController hotelTypeController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController rateperCoupleController = TextEditingController();

  List hotelPhotos = [];

  final NetworkApiServices _networkApiServices = NetworkApiServices();

  void submitInquiry() {
    debugPrint("Submitting Inquiry...");
  }

  final HotelRepo _hotelRepo = HotelRepo();

  @override
  void dispose() {
    clientNameController.dispose();
    destinationController.dispose();
    checkInDateController.dispose();
    checkOutDateController.dispose();
    roomsController.dispose();
    adultsController.dispose();
    childrenController.dispose();
    infantsController.dispose();
    mealPlanController.dispose();
    hotelNameController.dispose();
    _images.clear();
    setLoading(false);
    notifyListeners();
    super.dispose();
  }

  final GlobalKey<FormState> hotelFormKey = GlobalKey<FormState>();

  final List<File> _images = [];

  List<File> get images => _images;

  Future<void> checkPermissionsPhotos(BuildContext context) async {
    final status = await Permission.manageExternalStorage.request();

    if (status.isGranted) {
      await pickImage(context);
    } else if (status.isDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text("Storage permission is required to download the file.")),
      );
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    }
  }

  Future<void> pickImage(BuildContext context) async {
    final ImagePicker picker = ImagePicker();

    if (_images.length >= 10) {
      _showLimitDialog(context);
      return;
    }

    final List<XFile>? pickedFiles = await picker.pickMultiImage();

    if (pickedFiles != null) {
      int remainingSlots = 10 - _images.length;
      int imagesToAdd = pickedFiles.length > remainingSlots
          ? remainingSlots
          : pickedFiles.length;

      for (int i = 0; i < imagesToAdd; i++) {
        _images.add(File(pickedFiles[i].path));
      }

      notifyListeners();
    }

    if (_images.length >= 10) {
      _showLimitDialog(context);
    }

    // if (_images.length >= 10) {
    //   showDialog(
    //     context: context,
    //     builder: (context) => AlertDialog(
    //       title: Text("Limit Reached"),
    //       content: Text("You can only upload up to 10 photos."),
    //       actions: [
    //         TextButton(
    //           onPressed: () => Navigator.pop(context),
    //           child: Text("OK"),
    //         ),
    //       ],
    //     ),
    //   );
    //   return;
    // }

    // final ImagePicker picker = ImagePicker();
    // final List<XFile>? pickedFile = await picker.pickMultiImage();

    // if (pickedFile != null) {
    //   for (int i = 0; i < pickedFile.length; i++) {
    //     _images.add(File(pickedFile[i].path));
    //   }
    //   notifyListeners();
    // }
  }

  void _showLimitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Limit Reached"),
        content: Text("You can only upload up to 10 photos."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  void removeImage(int index) {
    _images.removeAt(index);
    notifyListeners();
  }

  DateTime? _selectedCheckInDate;

  DateTime? get selectedCheckInDate => _selectedCheckInDate;

  set selectedCheckInDate(DateTime? date) {
    _selectedCheckInDate = date;
    notifyListeners();
  }

  Future<DateTime?> selectCheckInDate(BuildContext context) async {
    DateTime currentDate = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: currentDate,
      lastDate: DateTime(2100),
    );
    return pickedDate;
  }

  Future<DateTime?> selectCheckOutDate(
      BuildContext context, DateTime? checkInDate) async {
    if (checkInDate == null) {
      Services.snackBarError(context, "Please select a check-in date first.");
      return null;
    }

    DateTime minCheckOutDate = checkInDate.add(Duration(days: 1));

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: minCheckOutDate,
      firstDate: minCheckOutDate,
      lastDate: DateTime(2100),
    );
    return pickedDate;
  }

  bool isLoading = false;


  void setLoading(bool newVal) {isLoading = newVal;
  notifyListeners();
  } 
 
  int pdfId = 0;
 HotelDetailModel hotelDetailList = HotelDetailModel();
  void setHotelDetailList(HotelDetailModel newValue) {
    hotelDetailList = newValue;
    notifyListeners();
  }

  String urlPdfFile = '';

  Future<void> hotelDetailData({required BuildContext context}) async {
    setLoading(true);
    try {
      Dio dio = Dio();
      String url = AppUrls.hotelDetail;

      List<MultipartFile> photoFiles = [];
      for (File image in _images) {
        String fileName = image.path.split('/').last;
        photoFiles
            .add(await MultipartFile.fromFile(image.path, filename: fileName));
      }

      FormData formData = FormData.fromMap({
        'hotel_name': hotelNameController.text,
        'client_name': clientNameController.text,
        'destination': destinationController.text,
        'check_in_date': checkInDateController.text,
        'check_out_date': checkOutDateController.text,
        'no_of_rooms': roomsController.text,
        'no_of_adults': adultsController.text,
        'no_of_children': childrenController.text,
        'no_of_infants': infantsController.text,
        'meal_plan': mealPlanController.text,
        'hotel_type': hotelTypeController.text,
        'budget': budgetController.text,
        'rate_per_couple': rateperCoupleController.text,
      });

      for (var file in _images) {
        String fileName = file.path.split('/').last;
        formData.files.add(MapEntry(
          'photos[]',
          await MultipartFile.fromFile(file.path, filename: fileName),
        ));
      }

      Map<String, dynamic> response =
          await _networkApiServices.imageApi(formData, url);

      HotelDetailModel hotelResponse = HotelDetailModel.fromJson(response);
      log("API Response: ${jsonEncode(hotelResponse)}");

      if (hotelResponse.status == 200) {
        debugPrint('Hotel Inquiry success');
        setLoading(false);
        if (context.mounted) {
          Services.snackBarSuccess(context, hotelResponse.message.toString());
        }

        setHotelDetailList(hotelResponse);

        urlPdfFile = hotelResponse.pdfUrl.toString();
        pdfId = hotelResponse.hotel!.id!;

        notifyListeners();
      } else {
        debugPrint('Error: ${hotelResponse.message.toString()}');
        if (context.mounted) {
          Services.snackBarError(context, hotelResponse.message.toString());
        }
      }
    } on DioException catch (e, s) {
      debugPrint(" Dio Error: ${e.message}");
      debugPrint(' StackTrace: $s');

      setLoading(false);
    } catch (e, s) {
      debugPrint(" Unexpected Error: $e");
      debugPrint(' StackTrace: $s');
      setLoading(false);
    }
    notifyListeners();
  }

  Future<void> checkPermissionsDownloadFile(
      BuildContext context, String pdfUrlfile) async {
    final status = await Permission.manageExternalStorage.request();

    if (status.isGranted) {
      await downloadFile(context, pdfUrlfile);
    } else if (status.isDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text("Storage permission is required to download the file.")),
      );
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    }
  }

  Future<void> downloadFile(BuildContext context, String url) async {
    setLoading(true);
    try {
      Dio dio = Dio();
      String fileName = url.split('/').last;

      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
      }

      if (directory == null) {
        throw Exception("Unable to access storage");
      }

      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      String savePath = "${directory.path}/$fileName";

      await dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            double progress = (received / total) * 100;
            Services.snackBarSuccess(
                context, "Downloading... ${progress.toStringAsFixed(0)}%");
          }
        },
      );

      Services.snackBarSuccess(
          context, "File downloaded successfully: $savePath");
      openDownloadedFile(savePath, context);
      clearAll();
    } catch (e) {
      debugPrint("Error downloading file: $e");
      Services.snackBarError(context, "Error downloading file: $e");
    } finally {
      setLoading(false);
    }
  }

  void openDownloadedFile(String filePath, BuildContext context) {
    try {
      OpenFilex.open(filePath);
    } catch (e) {
      Services.snackBarError(context, "Unable to open file: $e");
    }
  }

  void clearAll() {
    clientNameController.clear();
    destinationController.clear();
    checkInDateController.clear();
    checkOutDateController.clear();
    roomsController.clear();
    adultsController.clear();
    childrenController.clear();
    infantsController.clear();
    mealPlanController.clear();
    hotelTypeController.clear();
    hotelNameController.clear();
    budgetController.clear();
    rateperCoupleController.clear();
    _images.clear();
    setLoading(false);
    notifyListeners();
  }

  Future<void> deleteHotelPdf(BuildContext context) async {
    Map<String, dynamic> data = {
      'id': pdfId,
    };
    Map<String, dynamic> response = await _hotelRepo.deleteHotelApi(data);

    try {
      setLoading(true);
      if (response['status'] == 200) {
        setLoading(false);

        Services.offAll(AppRoutes.homePage);
        debugPrint('Successs');

        Services.snackBarSuccess(
          context,
          " 'Pdf Deleted...!'",
        );
        pdfId = 0;
        urlPdfFile = '';
        clearAll();
      }
    } catch (e) {
      setLoading(false);
      Services.snackBarSuccess(
        context,
        ' Something went wrong. Please try again.',
      );
    }
  }
}
