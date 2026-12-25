import 'package:flutter/foundation.dart';
import 'package:irish_holiday/database/local_database.dart';
import 'package:irish_holiday/provider/safe_change_notifier.dart';

class HomeProvider extends SafeChangeNotifier {
  Map<String, dynamic>? tripPlan;
  int inquiryCount = 0;
  int checklistTotal = 0;
  int checklistCompleted = 0;

  Future<void> load() async {
    try {
      final database = LocalDatabase.instance;
      final history = await database.getInquiryHistory();
      final checklist = await database.getChecklist();
      tripPlan = await database.getTripPlan();
      inquiryCount = history.length;
      checklistTotal = checklist.length;
      checklistCompleted =
          checklist.where((item) => item['completed'] == 1).length;
      notifyListeners();
    } catch (error) {
      debugPrint('Unable to load home data: $error');
    }
  }
}
