import 'package:irish_holiday/database/local_database.dart';

class PackageRepo {
  final LocalDatabase _database = LocalDatabase.instance;

  Future<Map<String, dynamic>> createPackage(Map<String, dynamic> data) async {
    final id = await _database.insertPackageInquiry(data);
    final package = Map<String, dynamic>.from(data);
    package['id'] = id;
    package['pdf_link'] = data['pdf_path'];
    return {
      'status': 200,
      'message': 'Package inquiry saved offline.',
      'package': package,
      'pdf_url': data['pdf_path'],
    };
  }

  Future<Map<String, dynamic>> deletePackageApi(
      Map<String, dynamic> data) async {
    await _database.deletePackageInquiry(data['id'] as int);
    return {'status': 200, 'message': 'Package inquiry deleted.'};
  }
}
