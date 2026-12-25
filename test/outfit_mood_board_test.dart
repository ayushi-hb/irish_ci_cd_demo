import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irish_holiday/custom_widget/outfit_mood_board_card.dart';
import 'package:irish_holiday/utils/device_size.dart';
import 'package:irish_holiday/utils/outfit_mood_board.dart';

void main() {
  OutfitMoodBoard board(String destination, String gender, int age) =>
      OutfitMoodBoard.forTrip(
        destination: destination,
        gender: gender,
        age: age,
      );
  Set<String> labels(OutfitMoodBoard board) => {
        for (final look in board.looks)
          for (final piece in look.pieces) piece.label,
      };

  test('looks follow the place', () {
    expect(board('Goa', 'Male', 30).looks.first.title, 'Beach day');
    expect(board('Manali', 'Male', 30).looks.map((look) => look.title),
        contains('Cosy cold day'));
    expect(board('Kashmir', 'Male', 30).localStyles.single.title,
        'Pheran and pashmina');
  });

  test('pieces follow gender and age', () {
    expect(
        labels(board('Dubai', 'Female', 30)), contains('Headscarf or shawl'));
    expect(labels(board('Dubai', 'Male', 30)),
        contains('Collared shirt or kurta'));
    expect(labels(board('Goa', 'Female', 6)), contains('UV swim suit'));
    expect(labels(board('Goa', 'Female', 70)), contains('Non-slip sandals'));
  });

  test('unknown places still get looks', () {
    expect(board('Atlantis', 'Prefer not to say', 18).looks, isNotEmpty);
  });

  testWidgets('board fits narrow screens with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (place, gender, age) in [
      ('Goa', 'Female', 30),
      ('Ladakh', 'Male', 2),
      ('Ireland', 'Non-binary', 70),
    ]) {
      await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.6,
          child: child!,
        ),
        home: Builder(builder: (context) {
          DeviceSize.init(context);
          return Scaffold(
            body: SingleChildScrollView(
              child: OutfitMoodBoardCard(
                destination: place,
                gender: gender,
                age: age,
              ),
            ),
          );
        }),
      ));
      expect(find.text('Outfit mood board'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
