class HotelDetailModel {
  int? status;
  String? message;
  Hotel? hotel;
  String? pdfUrl;

  HotelDetailModel({this.status, this.message, this.hotel, this.pdfUrl});

  HotelDetailModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    hotel = json['hotel'] != null ? Hotel.fromJson(json['hotel']) : null;
    pdfUrl = json['pdf_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (hotel != null) {
      data['hotel'] = hotel!.toJson();
    }
    data['pdf_url'] = pdfUrl;
    return data;
  }
}

class Hotel {
  dynamic hotelName;
  dynamic clientName;
  dynamic destination;
  dynamic checkInDate;
  dynamic checkOutDate;
  dynamic noOfRooms;
  dynamic noOfAdults;
  dynamic noOfChildren;
  dynamic noOfInfants;
  dynamic mealPlan;
  dynamic hotelType;
  dynamic budget;
  dynamic ratePerCouple;
  List<String>? photos;
  dynamic updatedAt;
  dynamic createdAt;
  int? id;
  String? pdfLink;

  Hotel(
      {this.hotelName,
      this.clientName,
      this.destination,
      this.checkInDate,
      this.checkOutDate,
      this.noOfRooms,
      this.noOfAdults,
      this.noOfChildren,
      this.noOfInfants,
      this.mealPlan,
      this.hotelType,
      this.budget,
      this.ratePerCouple,
      this.photos,
      this.updatedAt,
      this.createdAt,
      this.id,
      this.pdfLink});

  Hotel.fromJson(Map<String, dynamic> json) {
    hotelName = json['hotel_name'];
    clientName = json['client_name'];
    destination = json['destination'];
    checkInDate = json['check_in_date'];
    checkOutDate = json['check_out_date'];
    noOfRooms = json['no_of_rooms'];
    noOfAdults = json['no_of_adults'];
    noOfChildren = json['no_of_children'];
    noOfInfants = json['no_of_infants'];
    mealPlan = json['meal_plan'];
    hotelType = json['hotel_type'];
    budget = json['budget'];
    ratePerCouple = json['rate_per_couple'];
    photos = json['photos'].cast<String>();
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
    pdfLink = json['pdf_link'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['hotel_name'] = hotelName;
    data['client_name'] = clientName;
    data['destination'] = destination;
    data['check_in_date'] = checkInDate;
    data['check_out_date'] = checkOutDate;
    data['no_of_rooms'] = noOfRooms;
    data['no_of_adults'] = noOfAdults;
    data['no_of_children'] = noOfChildren;
    data['no_of_infants'] = noOfInfants;
    data['meal_plan'] = mealPlan;
    data['hotel_type'] = hotelType;
    data['budget'] = budget;
    data['rate_per_couple'] = ratePerCouple;
    data['photos'] = photos;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    data['pdf_link'] = pdfLink;
    return data;
  }
}
