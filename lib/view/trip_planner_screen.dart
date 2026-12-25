import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/provider/trip_planner_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:provider/provider.dart';

class TripPlannerScreen extends StatelessWidget {
  const TripPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TripPlannerProvider()..load(),
      child: const _TripPlannerView(),
    );
  }
}

class _TripPlannerView extends StatelessWidget {
  const _TripPlannerView();

  Future<void> _pickDate(BuildContext context) async {
    final trip = context.read<TripPlannerProvider>();
    final date = await showDatePicker(
      context: context,
      initialDate: trip.travelDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 1)),
      lastDate: DateTime(2100),
      helpText: 'Choose travel date',
    );
    if (date != null) {
      trip.setTravelDate(date);
    }
  }

  Future<void> _save(BuildContext context) async {
    final saved = await context.read<TripPlannerProvider>().save();
    if (!context.mounted) {
      return;
    }
    if (saved) {
      Services.snackBarSuccess(context, 'Trip plan saved offline.');
      Navigator.pop(context);
    } else {
      Services.snackBarError(
        context,
        'Add trip name, destination, a valid age and travel date.',
      );
    }
  }

  Future<void> _clear(BuildContext context) async {
    final trip = context.read<TripPlannerProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Clear trip plan?'),
        content: Text('This removes your saved next-trip details.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await trip.clear();
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _prepareChecklist(BuildContext context) async {
    final trip = context.read<TripPlannerProvider>();
    final prepared = await trip.prepareChecklist();
    if (!context.mounted) {
      return;
    }
    if (prepared) {
      Services.snackBarSuccess(
        context,
        'Travel essentials added for ${trip.destination}.',
      );
    } else {
      Services.snackBarError(context, 'Add a destination first.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripPlannerProvider>();
    return Scaffold(
      body: MainImage(
        child: Column(
          children: [
            MainAppbar(title: 'My next trip'),
            Expanded(
              child: trip.loading
                  ? Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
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
                            controller: trip.tripNameController,
                            decoration: InputDecoration(
                              hintText: 'Summer getaway',
                              prefixIcon: Icon(Icons.beach_access_rounded),
                            ),
                          ),
                          18.sbh,
                          Text('Destination', style: AppTextStyles.textMbold()),
                          8.sbh,
                          TextField(
                            controller: trip.destinationController,
                            decoration: InputDecoration(
                              hintText: 'City or country',
                              prefixIcon: Icon(Icons.place_rounded),
                            ),
                          ),
                          18.sbh,
                          Text('Gender', style: AppTextStyles.textMbold()),
                          8.sbh,
                          DropdownButtonFormField<String>(
                            initialValue: trip.gender,
                            decoration: InputDecoration(
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            items: [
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
                                trip.setGender(value);
                              }
                            },
                          ),
                          18.sbh,
                          Text('Age', style: AppTextStyles.textMbold()),
                          8.sbh,
                          TextField(
                            controller: trip.ageController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: '18',
                              prefixIcon: Icon(Icons.cake_outlined),
                            ),
                          ),
                          18.sbh,
                          Text('Travel date', style: AppTextStyles.textMbold()),
                          8.sbh,
                          InkWell(
                            onTap: () => _pickDate(context),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: EdgeInsets.all(18),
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
                                      trip.travelDate == null
                                          ? 'Choose date'
                                          : DateFormat('EEEE, dd MMM yyyy')
                                              .format(trip.travelDate!),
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
                            controller: trip.notesController,
                            minLines: 4,
                            maxLines: 7,
                            decoration: InputDecoration(
                              hintText:
                                  'Flight details, must-see places, reminders...',
                              alignLabelWithHint: true,
                            ),
                          ),
                          22.sbh,
                          OutlinedButton.icon(
                            onPressed: () => _prepareChecklist(context),
                            icon: Icon(Icons.auto_awesome_rounded),
                            label: Text('Generate Smart AI checklist'),
                          ),
                          18.sbh,
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _save(context),
                              icon: Icon(Icons.save_rounded),
                              label: Text('Save trip'),
                            ),
                          ),
                          if (trip.hasDetails) ...[
                            10.sbh,
                            SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                onPressed: () => _clear(context),
                                child: Text('Clear trip plan'),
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
