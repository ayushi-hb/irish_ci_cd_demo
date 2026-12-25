import 'package:flutter/material.dart';
import 'package:irish_holiday/database/local_database.dart';
import 'package:irish_holiday/provider/safe_change_notifier.dart';

class TripPlannerProvider extends SafeChangeNotifier {
  final tripNameController = TextEditingController();
  final destinationController = TextEditingController();
  final notesController = TextEditingController();
  final ageController = TextEditingController(text: '18');

  DateTime? _travelDate;
  String _gender = 'Prefer not to say';
  bool _loading = true;

  DateTime? get travelDate => _travelDate;
  String get gender => _gender;
  bool get loading => _loading;
  String get destination => destinationController.text.trim();
  bool get hasDetails =>
      tripNameController.text.isNotEmpty ||
      destinationController.text.isNotEmpty;

  Future<void> load() async {
    try {
      final plan = await LocalDatabase.instance.getTripPlan();
      if (plan != null) {
        tripNameController.text = plan['trip_name'].toString();
        destinationController.text = plan['destination'].toString();
        notesController.text = plan['notes']?.toString() ?? '';
        ageController.text = plan['age']?.toString() ?? '18';
        _gender = plan['gender']?.toString() ?? 'Prefer not to say';
        _travelDate = DateTime.tryParse(plan['travel_date'].toString());
      }
    } catch (error) {
      debugPrint('Unable to load trip plan: $error');
    }
    _loading = false;
    notifyListeners();
  }

  void setTravelDate(DateTime value) {
    _travelDate = value;
    notifyListeners();
  }

  void setGender(String value) {
    _gender = value;
    notifyListeners();
  }

  /// Returns false when a required detail is missing.
  Future<bool> save() async {
    final tripName = tripNameController.text.trim();
    final age = int.tryParse(ageController.text.trim());
    final date = _travelDate;
    if (tripName.isEmpty ||
        destination.isEmpty ||
        date == null ||
        age == null ||
        age < 1 ||
        age > 120) {
      return false;
    }
    await LocalDatabase.instance.saveTripPlan(
      tripName: tripName,
      destination: destination,
      travelDate: date.toIso8601String(),
      notes: notesController.text,
      gender: _gender,
      age: age,
    );
    return true;
  }

  Future<void> clear() => LocalDatabase.instance.clearTripPlan();

  /// Returns false when there is no destination yet.
  Future<bool> prepareChecklist() async {
    if (destination.isEmpty) {
      return false;
    }
    await LocalDatabase.instance.seedTravelChecklist(
      destination: destination,
      gender: _gender,
      age: int.tryParse(ageController.text.trim()) ?? 18,
    );
    return true;
  }

  @override
  void dispose() {
    tripNameController.dispose();
    destinationController.dispose();
    notesController.dispose();
    ageController.dispose();
    super.dispose();
  }
}
