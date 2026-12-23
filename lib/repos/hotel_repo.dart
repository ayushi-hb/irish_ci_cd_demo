import 'package:irish_holiday/database/local_database.dart';

class HotelRepo {
  final LocalDatabase _database = LocalDatabase.instance;

  Future<Map<String, dynamic>> createHotel(Map<String, dynamic> data) async {
    final id = await _database.insertHotelInquiry(data);
    final hotel = Map<String, dynamic>.from(data);
    hotel['id'] = id;
    hotel['pdf_link'] = data['pdf_path'];
    return {
      'status': 200,
      'message': 'Hotel inquiry saved offline.',
      'hotel': hotel,
      'pdf_url': data['pdf_path'],
    };
  }

  Future<Map<String, dynamic>> deleteHotelApi(Map<String, dynamic> data) async {
    await _database.deleteHotelInquiry(data['id'] as int);
    return {'status': 200, 'message': 'Hotel inquiry deleted.'};
  }
}
