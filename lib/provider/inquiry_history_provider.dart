import 'dart:io';

import 'package:flutter/material.dart';
import 'package:irish_holiday/database/local_database.dart';
import 'package:irish_holiday/provider/safe_change_notifier.dart';

class InquiryHistoryProvider extends SafeChangeNotifier {
  final searchController = TextEditingController();

  List<Map<String, dynamic>> _history = [];
  String _filter = 'All';
  String _search = '';
  bool _loading = true;
  bool _hasError = false;

  String get filter => _filter;
  String get search => _search;
  bool get loading => _loading;
  bool get hasError => _hasError;
  bool get hasActiveFilter => _search.isNotEmpty || _filter != 'All';

  List<Map<String, dynamic>> get items {
    return _history.where((item) {
      final typeMatches = _filter == 'All' ||
          (_filter == 'Hotels' && item['type'] == 'hotel') ||
          (_filter == 'Packages' && item['type'] == 'package');
      final searchable =
          item.values.where((value) => value is! List).join(' ').toLowerCase();
      return typeMatches &&
          (_search.isEmpty || searchable.contains(_search.toLowerCase()));
    }).toList();
  }

  Future<void> load() async {
    try {
      _history = await LocalDatabase.instance.getInquiryHistory();
      _hasError = false;
    } catch (_) {
      _hasError = true;
    }
    _loading = false;
    notifyListeners();
  }

  void setSearch(String value) {
    _search = value.trim();
    notifyListeners();
  }

  void setFilter(String value) {
    _filter = value;
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    setSearch('');
  }

  void clearFilters() {
    _filter = 'All';
    clearSearch();
  }

  Future<void> delete(Map<String, dynamic> item) async {
    if (item['type'] == 'hotel') {
      await LocalDatabase.instance.deleteHotelInquiry(item['id'] as int);
    } else {
      await LocalDatabase.instance.deletePackageInquiry(item['id'] as int);
    }
    await _deleteLocalFiles(item);
    await load();
  }

  Future<void> _deleteLocalFiles(Map<String, dynamic> item) async {
    final paths = <String>[
      item['pdf_path']?.toString() ?? '',
      ...(item['photos'] as List<dynamic>? ?? [])
          .map((photo) => photo.toString()),
    ];
    for (final path in paths.where((path) => path.isNotEmpty)) {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
