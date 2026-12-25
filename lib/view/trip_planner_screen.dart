import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/database/local_database.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';

class TripPlannerScreen extends StatefulWidget {
    TripPlannerScreen({super.key});

  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  final _tripNameController = TextEditingController();
  final _destinationController = TextEditingController();
  final _notesController = TextEditingController();
  final _ageController = TextEditingController(text: '18');
  DateTime? _travelDate;
  String _gender = 'Prefer not to say';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  @override
  void dispose() {
    _tripNameController.dispose();
    _destinationController.dispose();
    _notesController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadPlan() async {
    final plan = await LocalDatabase.instance.getTripPlan();
    if (!mounted) {
      return;
    }
    if (plan != null) {
      _tripNameController.text = plan['trip_name'].toString();
      _destinationController.text = plan['destination'].toString();
      _notesController.text = plan['notes']?.toString() ?? '';
      _gender = plan['gender']?.toString() ?? 'Prefer not to say';
      _ageController.text = plan['age']?.toString() ?? '18';
      _travelDate = DateTime.tryParse(plan['travel_date'].toString());
    }
    setState(() => _loading = false);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _travelDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(  Duration(days: 1)),
      lastDate: DateTime(2100),
      helpText: 'Choose travel date',
    );
    if (date != null) {
      setState(() => _travelDate = date);
    }
  }

  Future<void> _save() async {
    final tripName = _tripNameController.text.trim();
    final destination = _destinationController.text.trim();
    final age = int.tryParse(_ageController.text.trim());
    if (tripName.isEmpty ||
        destination.isEmpty ||
        _travelDate == null ||
        age == null ||
        age < 1 ||
        age > 120) {
      Services.snackBarError(
        context,
        'Add trip name, destination and travel date.',
      );
      return;
    }
    await LocalDatabase.instance.saveTripPlan(
      tripName: tripName,
      destination: destination,
      travelDate: _travelDate!.toIso8601String(),
      notes: _notesController.text,
      gender: _gender,
      age: age,
    );
    if (mounted) {
      Services.snackBarSuccess(context, 'Trip plan saved offline.');
      Navigator.pop(context);
    }
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   Text('Clear trip plan?'),
        content:   Text('This removes your saved next-trip details.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:   Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child:   Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await LocalDatabase.instance.clearTripPlan();
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _prepareChecklist() async {
    final destination = _destinationController.text.trim();
    if (destination.isEmpty) {
      Services.snackBarError(context, 'Add a destination first.');
      return;
    }
    final age = int.tryParse(_ageController.text.trim()) ?? 18;
    await LocalDatabase.instance.seedTravelChecklist(
      destination: destination,
      gender: _gender,
      age: age,
    );
    if (mounted) {
      Services.snackBarSuccess(
        context,
        'Travel essentials added for $destination.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainImage(
        child: Column(
          children: [
              MainAppbar(title: 'My next trip'),
            Expanded(
              child: _loading
                  ?   Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding:   EdgeInsets.fromLTRB(20, 20, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding:   EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              gradient:   LinearGradient(
                                colors: [
                                  AppColors.ink,
                                  AppColors.apppdarkGreenColor,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                  Icon(
                                  Icons.flight_takeoff_rounded,
                                  color: AppColors.accent,
                                  size: 34,
                                ),
                                14.sbh,
                                Text(
                                  'Make your next escape feel effortless.',
                                  style: AppTextStyles.textMWhite(),
                                ),
                                6.sbh,
                                Text(
                                  'Smart AI uses your destination, gender and age to prepare a precise offline checklist.',
                                  style: AppTextStyles.textSGrey().copyWith(
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          24.sbh,
                          Text('Trip name', style: AppTextStyles.textMbold()),
                          8.sbh,
                          TextField(
                            controller: _tripNameController,
                            decoration:   InputDecoration(
                              hintText: 'Summer getaway',
                              prefixIcon: Icon(Icons.beach_access_rounded),
                            ),
                          ),
                          18.sbh,
                          Text('Destination', style: AppTextStyles.textMbold()),
                          8.sbh,
                          TextField(
                            controller: _destinationController,
                            decoration:   InputDecoration(
                              hintText: 'City or country',
                              prefixIcon: Icon(Icons.place_rounded),
                            ),
                          ),
                          18.sbh,
                          Text('Gender', style: AppTextStyles.textMbold()),
                          8.sbh,
                          DropdownButtonFormField<String>(
                            initialValue: _gender,
                            decoration:  InputDecoration(
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            items:  [
                              'Female',
                              'Male',
                              'Non-binary',
                              'Prefer not to say',
                            ]
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _gender = value);
                              }
                            },
                          ),
                          18.sbh,
                          Text('Age', style: AppTextStyles.textMbold()),
                          8.sbh,
                          TextField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            decoration:   InputDecoration(
                              hintText: '18',
                              prefixIcon: Icon(Icons.cake_outlined),
                            ),
                          ),
                          18.sbh,
                          Text('Travel date', style: AppTextStyles.textMbold()),
                          8.sbh,
                          InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding:   EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: Row(
                                children: [
                                    Icon(
                                    Icons.calendar_month_rounded,
                                    color: AppColors.apppdarkGreenColor,
                                  ),
                                  12.sbw,
                                  Expanded(
                                    child: Text(
                                      _travelDate == null
                                          ? 'Choose date'
                                          : DateFormat('EEEE, dd MMM yyyy')
                                              .format(_travelDate!),
                                      style: AppTextStyles.textM(),
                                    ),
                                  ),
                                    Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                          18.sbh,
                          Text('Notes', style: AppTextStyles.textMbold()),
                          8.sbh,
                          TextField(
                            controller: _notesController,
                            minLines: 4,
                            maxLines: 7,
                            decoration:   InputDecoration(
                              hintText:
                                  'Flight details, must-see places, reminders...',
                              alignLabelWithHint: true,
                            ),
                          ),
                          22.sbh,
                          OutlinedButton.icon(
                            onPressed: _prepareChecklist,
                            icon:   Icon(Icons.auto_awesome_rounded),
                            label:   Text('Generate Smart AI checklist'),
                          ),
                          18.sbh,
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _save,
                              icon:   Icon(Icons.save_rounded),
                              label:   Text('Save trip'),
                            ),
                          ),
                          if (_tripNameController.text.isNotEmpty ||
                              _destinationController.text.isNotEmpty) ...[
                            10.sbh,
                            SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                onPressed: _clear,
                                child:   Text('Clear trip plan'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
