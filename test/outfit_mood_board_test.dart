import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irish_holiday/custom_widget/outfit_mood_board_card.dart';
import 'package:irish_holiday/utils/device_size.dart';
import 'package:irish_holiday/utils/outfit_mood_board.dart';
import 'package:irish_holiday/utils/smart_checklist_engine.dart';

void main() {
  List<OutfitPin> pins(String destination, String gender, int age) =>
      OutfitMoodBoard.forTrip(
        destination: destination,
        gender: gender,
        age: age,
      ).pins;
  Iterable<String> names(List<OutfitPin> pins) => pins.map((pin) => pin.name);

  test('every trip gets enough pins that suit the traveller', () {
    for (final place in ['Goa', 'Kashmir', 'Dubai', 'Ireland', 'Kenya', '?']) {
      for (final gender in ['Female', 'Male', 'Non-binary']) {
        for (final age in [1, 4, 9, 15, 25, 45, 70]) {
          final result = pins(place, gender, age);
          final reason = '$place $gender $age';
          expect(result.length, greaterThanOrEqualTo(5), reason: reason);
          expect(names(result).toSet().length, result.length, reason: reason);
          for (final pin in result) {
            expect(pin.ages, contains(AgeGroup.fromAge(age)), reason: reason);
            expect(File(pin.asset).existsSync(), isTrue, reason: pin.asset);
            if (gender == 'Female') {
              expect(pin.gender, isNot(OutfitGender.male), reason: reason);
            }
            if (gender == 'Male') {
              expect(pin.gender, isNot(OutfitGender.female), reason: reason);
            }
          }
        }
      }
    }
  });

  test('regional clothes only show for their region', () {
    expect(names(pins('Rajasthan', 'Female', 30)), contains('yellow_kurta'));
    expect(names(pins('Dubai', 'Female', 30)), isNot(contains('yellow_kurta')));
    expect(names(pins('Japan', 'Female', 30)), contains('yukata_bamboo'));
  });

  test('beach trips open with beach looks', () {
    expect(
      pins('Goa', 'Female', 28).first.traits.map((trait) => trait.name),
      contains('beach'),
    );
  });

  test('modest and cold trips leave out unsuitable looks', () {
    expect(pins('Dubai', 'Female', 25).where((pin) => pin.bare), isEmpty);
    expect(names(pins('Manali', 'Male', 25)), isNot(contains('tie_dye_tee')));
  });

  testWidgets('board opens in full and shows a pin on small screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.5,
        child: child!,
      ),
      home: Builder(builder: (context) {
        DeviceSize.init(context);
        return const Scaffold(
          body: SingleChildScrollView(
            child: OutfitMoodBoardCard(
              destination: 'Goa',
              gender: 'Female',
              age: 28,
            ),
          ),
        );
      }),
    ));
    final seeAll = find.textContaining('See all');
    await tester.ensureVisible(seeAll);
    await tester.tap(seeAll);
    await tester.pumpAndSettle();
    expect(find.text('Goa outfits'), findsOneWidget);

    await tester.tap(find.byType(Image).first);
    await tester.pumpAndSettle();
    expect(find.text('What to pack'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
