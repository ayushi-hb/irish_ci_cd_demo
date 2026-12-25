import 'package:flutter/material.dart';
import 'package:irish_holiday/database/local_database.dart';
import 'package:irish_holiday/provider/safe_change_notifier.dart';

class ChecklistProvider extends SafeChangeNotifier {
  static const allDestinations = 'All';

  final itemController = TextEditingController();
  final itemFocusNode = FocusNode();

  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _profiles = [];
  String _currentDestination = 'General';
  String _destinationFilter = allDestinations;
  bool _loading = true;

  bool get loading => _loading;
  bool get isEmpty => _items.isEmpty;
  String get destinationFilter => _destinationFilter;

  List<String> get destinations =>
      _items.map((item) => item['destination'].toString()).toSet().toList()
        ..sort();

  List<Map<String, dynamic>> get visibleItems =>
      _destinationFilter == allDestinations
          ? _items
          : _items
              .where((item) => item['destination'] == _destinationFilter)
              .toList();

  int get completedCount =>
      visibleItems.where((item) => item['completed'] == 1).length;

  /// Profile of the selected destination, or the newest one under "All".
  Map<String, dynamic>? get activeProfile {
    final known = destinations;
    for (final profile in _profiles) {
      final destination = profile['destination'];
      if (_destinationFilter == allDestinations
          ? known.contains(destination)
          : destination == _destinationFilter) {
        return profile;
      }
    }
    return null;
  }

  Future<void> load() async {
    try {
      final database = LocalDatabase.instance;
      final plan = await database.getTripPlan();
      final destination = plan?['destination']?.toString().trim() ?? '';
      _currentDestination = destination.isEmpty ? 'General' : destination;
      _profiles = await database.getChecklistProfiles();
      _items = await database.getChecklist();
    } catch (error) {
      debugPrint('Unable to load checklist: $error');
    }
    _loading = false;
    notifyListeners();
  }

  void selectDestination(String destination) {
    _destinationFilter = destination;
    notifyListeners();
  }

  /// Returns false when nothing was typed.
  Future<bool> addItem() async {
    final title = itemController.text.trim();
    if (title.isEmpty) {
      return false;
    }
    itemController.clear();
    await LocalDatabase.instance.addChecklistItem(
      title,
      destination: _currentDestination,
    );
    await load();
    return true;
  }

  Future<void> toggleItem(int id, bool completed) async {
    await LocalDatabase.instance.toggleChecklistItem(id, completed);
    await load();
  }

  Future<void> deleteItem(int id) async {
    await LocalDatabase.instance.deleteChecklistItem(id);
    await load();
  }

  Future<void> clearCompleted() async {
    await LocalDatabase.instance.clearCompletedChecklist(
      destination: _destinationFilter,
    );
    await load();
  }

  @override
  void dispose() {
    itemController.dispose();
    itemFocusNode.dispose();
    super.dispose();
  }
}
