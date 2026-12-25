import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/database/local_database.dart';
import 'package:irish_holiday/provider/hotel_provider.dart';
import 'package:irish_holiday/provider/package_provider.dart';
import 'package:irish_holiday/utils/extensions.dart';
import 'package:irish_holiday/utils/motion.dart';
import 'package:irish_holiday/utils/services.dart';
import 'package:irish_holiday/values/app_routes.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Map<String, dynamic>>> _historyFuture;
  late Future<List<Map<String, dynamic>>> _checklistFuture;
  late Future<Map<String, dynamic>?> _tripFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = LocalDatabase.instance.getInquiryHistory();
    _checklistFuture = LocalDatabase.instance.getChecklist();
    _tripFuture = LocalDatabase.instance.getTripPlan();
  }

  void _refreshHistory() {
    setState(() {
      _historyFuture = LocalDatabase.instance.getInquiryHistory();
      _checklistFuture = LocalDatabase.instance.getChecklist();
      _tripFuture = LocalDatabase.instance.getTripPlan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: MainImage(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeSlideIn(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ROAMORA',
                                style: AppTextStyles.textSSemiBold()),
                            4.sbh,
                            Text('Plan your next escape',
                                style: AppTextStyles.textXLBoldGreen()),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _logoutPopUp(context),
                        icon: const Icon(Icons.logout_rounded),
                        color: AppColors.apppdarkGreenColor,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.all(13),
                        ),
                        tooltip: 'Log out',
                      ),
                    ],
                  ),
                ),
                24.sbh,
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.ink, AppColors.apppdarkGreenColor],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.apppdarkGreenColor
                              .withCustomOpacity(0.24),
                          blurRadius: 24,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            'YOUR JOURNEY STARTS HERE',
                            style: TextStyle(
                              color: AppColors.ink,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        16.sbh,
                        Text(
                          'Discover stays and holiday packages made for you.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                32.sbh,
                FadeSlideIn(
                  delay: Duration(milliseconds: 170),
                  child: FutureBuilder<Map<String, dynamic>?>(
                    future: _tripFuture,
                    builder: (context, snapshot) {
                      return _NextTripCard(
                        plan: snapshot.data,
                        onTap: () async {
                          await Navigator.pushNamed(
                              context, AppRoutes.tripPlannerPage);
                          if (mounted) {
                            _refreshHistory();
                          }
                        },
                      );
                    },
                  ),
                ),
                24.sbh,
                FadeSlideIn(
                  delay: const Duration(milliseconds: 230),
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: _historyFuture,
                    builder: (context, snapshot) {
                      final count = snapshot.data?.length ?? 0;
                      return _HistoryCard(
                        count: count,
                        onTap: () async {
                          await Navigator.pushNamed(
                              context, AppRoutes.inquiryHistoryPage);
                          if (mounted) {
                            _refreshHistory();
                          }
                        },
                      );
                    },
                  ),
                ),
                24.sbh,
                FadeSlideIn(
                  delay: const Duration(milliseconds: 290),
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: _checklistFuture,
                    builder: (context, snapshot) {
                      final items = snapshot.data ?? [];
                      final completed =
                          items.where((item) => item['completed'] == 1).length;
                      return _ChecklistCard(
                        total: items.length,
                        completed: completed,
                        onTap: () async {
                          await Navigator.pushNamed(
                              context, AppRoutes.travelChecklistPage);
                          if (mounted) {
                            _refreshHistory();
                          }
                        },
                      );
                    },
                  ),
                ),
                24.sbh,
                FadeSlideIn(
                  delay: const Duration(milliseconds: 350),
                  child: Text('What would you like to explore?',
                      style: AppTextStyles.textMbold()),
                ),
                6.sbh,
                Text('Choose a category to start your inquiry.',
                    style: AppTextStyles.textSGrey()),
                18.sbh,
                FadeSlideIn(
                  delay: const Duration(milliseconds: 410),
                  child: Row(
                    children: [
                      Expanded(
                        child: CategoryCard(
                          title: 'Hotels',
                          subtitle: 'Find the perfect stay',
                          icon: Icons.hotel_rounded,
                          onTap: () {
                            Provider.of<HotelInquiryProvider>(context,
                                    listen: false)
                                .clearAll();
                            Services.to(AppRoutes.hotelInquiryPage);
                          },
                        ),
                      ),
                      14.sbw,
                      Expanded(
                        child: CategoryCard(
                          title: 'Packages',
                          subtitle: 'Explore curated trips',
                          icon: Icons.luggage_rounded,
                          onTap: () {
                            Provider.of<PackageInquiryProvider>(context,
                                    listen: false)
                                .clearAll();
                            Services.to(AppRoutes.packageInquiryPage);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NextTripCard extends StatelessWidget {
  final Map<String, dynamic>? plan;
  final VoidCallback onTap;

  const _NextTripCard({required this.plan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final date = plan == null
        ? null
        : DateTime.tryParse(plan!['travel_date'].toString());
    final days = date?.difference(DateTime.now()).inDays;
    final countdown = days == null
        ? 'Plan your next escape'
        : days < 0
            ? 'Trip date has passed'
            : days == 0
                ? 'Your trip is today!'
                : '$days days to go';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.accent.withCustomOpacity(0.35),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.flight_takeoff_rounded,
                  color: AppColors.apppdarkGreenColor,
                  size: 28,
                ),
              ),
              14.sbw,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan == null
                          ? 'My next trip'
                          : plan!['trip_name'].toString(),
                      style: AppTextStyles.textMbold(),
                    ),
                    5.sbh,
                    Text(
                      plan == null
                          ? 'Add destination, date and notes'
                          : '${plan!['destination']} • $countdown',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.textSGrey(),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.apppdarkGreenColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  final int total;
  final int completed;
  final VoidCallback onTap;

  const _ChecklistCard({
    required this.total,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.softGreen,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.checklist_rounded,
                      color: AppColors.apppdarkGreenColor,
                    ),
                  ),
                  14.sbw,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Travel checklist',
                            style: AppTextStyles.textMbold()),
                        4.sbh,
                        Text(
                          total == 0
                              ? 'Start your offline packing plan'
                              : '$completed of $total items ready',
                          style: AppTextStyles.textSGrey(),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.apppdarkGreenColor,
                  ),
                ],
              ),
              14.sbh,
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: AppColors.softGreen,
                  color: AppColors.apppLightGreenColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _HistoryCard({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.inventory_2_rounded,
                    color: AppColors.apppdarkGreenColor),
              ),
              14.sbw,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saved inquiries', style: AppTextStyles.textMbold()),
                    4.sbh,
                    Text(
                      '$count offline ${count == 1 ? 'record' : 'records'}',
                      style: AppTextStyles.textSGrey(),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded,
                  color: AppColors.apppdarkGreenColor),
            ],
          ),
        ),
      ),
    );
  }
}

Widget CategoryCard({
  required String title,
  required String subtitle,
  required IconData icon,
  required VoidCallback onTap,
}) {
  return ScaleTap(
    onTap: onTap,
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 172,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: AppColors.apppdarkGreenColor, size: 26),
            ),
            const Spacer(),
            Text(title, style: AppTextStyles.textMbold()),
            5.sbh,
            Text(subtitle, style: AppTextStyles.textSGrey()),
          ],
        ),
      ),
    ),
  );
}

void _logoutPopUp(BuildContext context) {
  Services.showCommonDialog(
    context: context,
    widget: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Are you sure you want to log out?",
            style: TextStyle(
              color: AppColors.apppdarkGreenColor,
              fontSize: 16.sp,
            ),
          ),
          28.sbh,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () {
                  Services.back();
                },
                child: Text(
                  "Cancel",
                  style: AppTextStyles.textMblack(),
                ),
              ),
              TextButton(
                onPressed: () async {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  prefs.clear();
                  if (context.mounted) {
                    Services.to(AppRoutes.splashPage);
                  }
                },
                child: Text(
                  "Yes",
                  style: TextStyle(
                    color: AppColors.apppdarkGreenColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    ),
  );
}
