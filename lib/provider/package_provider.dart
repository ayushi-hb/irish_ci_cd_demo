import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:irish_holiday/network/network_api_services.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:irish_holiday/model/package_detail_model.dart';
import 'package:irish_holiday/repos/package_repo.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/app_urls.dart';
import 'package:open_filex/open_filex.dart';
import 'package:permission_handler/permission_handler.dart';

class PackageInquiryProvider with ChangeNotifier {
  final TextEditingController packageTypeController = TextEditingController();
  final TextEditingController packageNameController = TextEditingController();
  final TextEditingController clientNameController = TextEditingController();
  final TextEditingController guestController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();
  final TextEditingController cityNameController = TextEditingController();
  final TextEditingController hotelNameController = TextEditingController();
  final TextEditingController checkInDateController = TextEditingController();
  final TextEditingController checkOutDateController = TextEditingController();
  final TextEditingController mealPlanController = TextEditingController();
  final TextEditingController accommodationController = TextEditingController();
  final TextEditingController transportationController =
      TextEditingController();
  final TextEditingController inclusionController = TextEditingController();
  final TextEditingController exclusionController = TextEditingController();
  final TextEditingController itineraryController = TextEditingController();
  final TextEditingController termsController = TextEditingController();

  final NetworkApiServices _networkApiServices = NetworkApiServices();

  @override
  void dispose() {
    packageNameController.clear();
    packageTypeController.dispose();
    clientNameController.dispose();
    destinationController.dispose();
    cityNameController.dispose();
    hotelNameController.dispose();
    checkInDateController.dispose();
    checkOutDateController.dispose();
    mealPlanController.dispose();
    accommodationController.dispose();
    transportationController.dispose();
    inclusionController.dispose();
    exclusionController.dispose();
    itineraryController.dispose();
    termsController.dispose();
    super.dispose();
  }

  final PackageRepo _packageRepo = PackageRepo();

  final List<File> _images = [];
  final GlobalKey<FormState> packageFormKey = GlobalKey<FormState>();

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

  void setLoading(bool newVal) {
    isLoading = newVal;
    notifyListeners();
  }

  PackageDetailModel packageDetailList = PackageDetailModel();
  int pdfid = 0;

  void setPackagedetailList(PackageDetailModel newValue) {
    packageDetailList = newValue;
    notifyListeners();
  }

  String urlpdffile = '';

  Future<void> packageDetailData({required BuildContext context}) async {
    setLoading(true);
    notifyListeners();
    try {
      Dio dio = Dio();
      String url = AppUrls.packageDetailApi;

      List<MultipartFile> photoFiles = [];
      for (File image in _images) {
        String fileName = image.path.split('/').last;
        photoFiles
            .add(await MultipartFile.fromFile(image.path, filename: fileName));
      }

      FormData formData = FormData.fromMap({
        'package_type': packageTypeController.value.text,
        'package_name': packageNameController.text,
        'client_name': clientNameController.text,
        'destination': destinationController.text,
        'city_name': cityNameController.text,
        'hotel_name': hotelNameController.text,
        'check_in_date': checkInDateController.text,
        'check_out_date': checkOutDateController.text,
        'no_of_guests': guestController.text,
        'meal_plan': mealPlanController.text,
        'accommodation': accommodationController.text,
        'transportation': transportationController.text,
        'inclusion': inclusionController.text,
        'exclusion': exclusionController.text,
        'day_wise_itinerary': itineraryController.text,
        'terms_conditions': termsController.text,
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

      PackageDetailModel packageresponse =
          PackageDetailModel.fromJson(response);
      log("API Response: ${jsonEncode(packageresponse)}");

      if (packageresponse.status == 200) {
        debugPrint('Hotel Inquiry success');
        setLoading(false);
        notifyListeners();

        if (context.mounted) {
          Services.snackBarSuccess(context, packageresponse.message.toString());
        }

        setPackagedetailList(packageresponse);

        urlpdffile = packageresponse.pdfUrl.toString();
        pdfid = packageresponse.package!.id!;

        clearAll();
        notifyListeners();
      } else {
        debugPrint('Error: ${packageresponse.message.toString()}');
        if (context.mounted) {
          Services.snackBarError(context, packageresponse.message.toString());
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

  bool isDownloading = false;

  Future<void> checkPermissionsDownloadFile(
      BuildContext context, String pdfUrlfile) async {
    final status = await Permission.manageExternalStorage.request();

    if (status.isGranted) {
      await downloadPDFFile(context, pdfUrlfile);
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

  Future<void> downloadPDFFile(BuildContext context, String url) async {
    try {
      isDownloading = true;
      notifyListeners();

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
    } catch (e) {
      debugPrint("Error downloading file: $e");
      Services.snackBarError(context, "Error downloading file: $e");
    } finally {
      isDownloading = false;
      notifyListeners();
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
    packageTypeController.clear();
    clientNameController.clear();
    destinationController.clear();
    cityNameController.clear();
    hotelNameController.clear();
    checkInDateController.clear();
    checkOutDateController.clear();
    mealPlanController.clear();
    accommodationController.clear();
    transportationController.clear();
    inclusionController.clear();
    exclusionController.clear();
    itineraryController.clear();
    termsController.clear();
    packageNameController.clear();
    guestController.clear();

    _images.clear();
    setLoading(false);
    notifyListeners();
  }

  Future<void> deletePackagePdf(BuildContext context) async {
    Map<String, dynamic> data = {
      'id': pdfid,
    };
    Map<String, dynamic> response = await _packageRepo.deletePackageApi(data);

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
        pdfid = 0;
        urlpdffile = '';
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
