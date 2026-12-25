import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irish_holiday/custom_widget/main_textfeils.dart';
import 'package:irish_holiday/utils/device_size.dart';
import 'package:irish_holiday/view/inquiry_history_screen.dart';
import 'package:irish_holiday/view/travel_checklist_screen.dart';
import 'package:irish_holiday/view/trip_planner_screen.dart';

void main() {
  Future<void> open(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) {
        DeviceSize.init(context);
        return screen;
      }),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('password field shows and hides its text', (tester) async {
    final controller = TextEditingController(text: 'secret');
    addTearDown(controller.dispose);
    await open(
      tester,
      Scaffold(
        body: CustomTextField(
          hintText: 'Password',
          controller: controller,
          isPassword: true,
        ),
      ),
    );
    bool obscured() =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;
    expect(obscured(), isTrue);
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(obscured(), isFalse);
  });

  testWidgets('trip planner updates the chosen gender', (tester) async {
    await open(tester, const TripPlannerScreen());
    await tester.ensureVisible(find.text('Prefer not to say'));
    await tester.tap(find.text('Prefer not to say'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Female').last);
    await tester.pumpAndSettle();
    expect(find.text('Female'), findsOneWidget);
  });

  testWidgets('history search can be typed and cleared', (tester) async {
    await open(tester, const InquiryHistoryScreen());
    await tester.enterText(find.byType(TextField), 'goa');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(find.text('goa'), findsNothing);
    await tester.tap(find.text('Hotels'));
    await tester.pump();
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Hotels'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('empty checklist opens', (tester) async {
    await open(tester, const TravelChecklistScreen());
    expect(find.text('Your trip checklist is empty'), findsOneWidget);
  });
}
