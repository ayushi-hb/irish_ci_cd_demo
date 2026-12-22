class PackageDetailModel {
  int? status;
  String? message;
  Package? package;
  String? pdfUrl;

  PackageDetailModel({this.status, this.message, this.package, this.pdfUrl});

  PackageDetailModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    package =
        json['package'] != null ? new Package.fromJson(json['package']) : null;
    pdfUrl = json['pdf_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.package != null) {
      data['package'] = this.package!.toJson();
    }
    data['pdf_url'] = this.pdfUrl;
    return data;
  }
}

class Package {
   dynamic packageType;

 dynamic packageName;
 dynamic guest;
 dynamic clientName;
  dynamic destination;
  dynamic cityName;
  dynamic hotelName;
  dynamic checkInDate;
  dynamic checkOutDate;
  dynamic mealPlan;
  dynamic accommodation;
  dynamic transportation;
  dynamic inclusion;
  dynamic exclusion;
  dynamic dayWiseItinerary;
  dynamic termsConditions;
  List<String>? photos;
  dynamic updatedAt;
  dynamic createdAt;
  int? id;
  String? pdfLink;

  Package(
      {this.guest,
        this.packageType,
        this.packageName,
      this.clientName,
      this.destination,
      this.cityName,
      this.hotelName,
      this.checkInDate,
      this.checkOutDate,
      this.mealPlan,
      this.accommodation,
      this.transportation,
      this.inclusion,
      this.exclusion,
      this.dayWiseItinerary,
      this.termsConditions,
      this.photos,
      this.updatedAt,
      this.createdAt,
      this.id,
      this.pdfLink});

  Package.fromJson(Map<String, dynamic> json) {
        packageType = json['package_type'];

    packageName = json['package_name'];
    clientName = json['client_name'];
    destination = json['destination'];
    cityName = json['city_name'];
    hotelName = json['hotel_name'];
    checkInDate = json['check_in_date'];
    checkOutDate = json['check_out_date'];
    guest=json['no_of_guests'];
    mealPlan = json['meal_plan'];
    accommodation = json['accommodation'];
    transportation = json['transportation'];
    inclusion = json['inclusion'];
    exclusion = json['exclusion'];
    dayWiseItinerary = json['day_wise_itinerary'];
    termsConditions = json['terms_conditions'];
    photos = json['photos'].cast<String>();
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
    pdfLink = json['pdf_link'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
      data['package_type'] = this.packageType; 
      data['package_name'] = this.packageName;
    data['client_name'] = this.clientName;
    data['destination'] = this.destination;
    data['city_name'] = this.cityName;
    data['hotel_name'] = this.hotelName;
    data['check_in_date'] = this.checkInDate;
    data['check_out_date'] = this.checkOutDate;
        data['no_of_guests'] = this.guest;

    data['meal_plan'] = this.mealPlan;
    data['accommodation'] = this.accommodation;
    data['transportation'] = this.transportation;
    data['inclusion'] = this.inclusion;
    data['exclusion'] = this.exclusion;
    data['day_wise_itinerary'] = this.dayWiseItinerary;
    data['terms_conditions'] = this.termsConditions;
    data['photos'] = this.photos;
    data['updated_at'] = this.updatedAt;
    data['created_at'] = this.createdAt;
    data['id'] = this.id;
    data['pdf_link'] = this.pdfLink;
    return data;
  }
}
