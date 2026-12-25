import 'package:flutter_test/flutter_test.dart';
import 'package:irish_holiday/utils/smart_checklist_engine.dart';

void main() {
  test('Smart AI adds Goa, female and adult essentials', () {
    final items = SmartChecklistEngine.recommend(
      destination: 'Goa',
      gender: 'Female',
      age: 35,
    );
    final titles = items.map((item) => item.title).toSet();

    expect(titles, contains('Beach towel'));
    expect(titles, contains('Menstrual care kit'));
    expect(titles, contains('Basic first aid'));
  });

  test('Smart AI adds senior-specific essentials', () {
    final items = SmartChecklistEngine.recommend(
      destination: 'Europe',
      gender: 'Prefer not to say',
      age: 68,
    );
    final titles = items.map((item) => item.title).toSet();

    expect(titles, contains('Prescription medicines'));
    expect(titles, contains('Mobility support'));
    expect(titles, contains('Universal plug adapter'));
  });

  Set<String> titles(String destination, String gender, int age) =>
      SmartChecklistEngine.recommend(
        destination: destination,
        gender: gender,
        age: age,
      ).map((item) => item.title).toSet();

  test('the same place gives different items by age', () {
    expect(titles('Goa', 'Male', 1), contains('Swim diapers'));
    expect(titles('Goa', 'Male', 8), contains('Child life jacket'));
    expect(titles('Goa', 'Male', 70), contains('Non-slip water shoes'));
    expect(titles('Goa', 'Male', 30), isNot(contains('Swim diapers')));
  });

  test('the same place gives different items by gender', () {
    expect(titles('Dubai', 'Female', 30), contains('Headscarf or shawl'));
    expect(titles('Dubai', 'Male', 30), contains('Long trousers'));
    expect(titles('Dubai', 'Non-binary', 30), contains('Light scarf'));
  });

  test('personal care items respect age', () {
    expect(titles('Goa', 'Female', 2), isNot(contains('Menstrual care kit')));
    expect(titles('Goa', 'Female', 70), isNot(contains('Menstrual care kit')));
    expect(titles('Goa', 'Male', 5), isNot(contains('Shaving kit')));
  });

  test('young children get only the child-safe sunscreen', () {
    final result = titles('Goa', 'Female', 6);
    expect(result, contains('Child-safe sunscreen'));
    expect(result, isNot(contains('Sunscreen')));
  });

  test('places match whole words and can be combined', () {
    expect(
      titles('Leh and Goa', 'Male', 30),
      containsAll(['Beach towel', 'Altitude sickness plan']),
    );
    // "usa" is inside "Jerusalem" but must not match it.
    expect(titles('Jerusalem', 'Male', 30), contains('Offline city map'));
  });
}
