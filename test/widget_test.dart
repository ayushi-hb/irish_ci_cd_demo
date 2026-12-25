// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irish_holiday/provider/hotel_provider.dart';
import 'package:irish_holiday/provider/package_provider.dart';
import 'package:irish_holiday/utils/device_size.dart';
import 'package:irish_holiday/view/home_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Home screen renders offline inquiry choices',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => HotelInquiryProvider()),
          ChangeNotifierProvider(create: (_) => PackageInquiryProvider()),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              DeviceSize.init(context);
              return const HomeScreen();
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Plan your next escape'), findsOneWidget);
    expect(find.text('Saved inquiries'), findsOneWidget);
    expect(find.text('Hotels'), findsOneWidget);
    expect(find.text('Packages'), findsOneWidget);
  });
}
