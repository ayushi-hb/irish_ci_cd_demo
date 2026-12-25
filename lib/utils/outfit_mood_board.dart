import 'dart:ui';

import 'package:irish_holiday/utils/smart_checklist_engine.dart';
import 'package:irish_holiday/utils/smart_checklist_places.dart';

part 'outfit_pins.dart';

enum OutfitGender { female, male }

/// Pins with a region only show for trips to that region.
enum OutfitRegion { india, japan, uk }

/// One photo on the mood board.
class OutfitPin {
  final String name;

  /// Photo width divided by height.
  final double aspectRatio;
  final String title;
  final List<String> pieces;
  final Set<AgeGroup> ages;
  final Set<PlaceTrait> traits;

  /// Null suits everyone.
  final OutfitGender? gender;
  final OutfitRegion? region;

  /// Shows bare legs or shoulders, so it is left out of modest-dress trips.
  final bool bare;

  /// Shows a single item, not a whole look.
  final bool accessory;

  const OutfitPin(
    this.name,
    this.aspectRatio,
    this.title,
    this.pieces, {
    required this.ages,
    required this.traits,
    this.gender,
    this.region,
    this.bare = false,
    this.accessory = false,
  });

  String get asset => 'assets/outfits/$name.jpg';
}

class OutfitPalette {
  final String name;
  final Color main;
  final Color bottom;
  final Color layer;
  final Color neutral;
  final Color accent;

  const OutfitPalette(
    this.name, {
    required this.main,
    required this.bottom,
    required this.layer,
    required this.neutral,
    required this.accent,
  });

  List<Color> get colors => [main, bottom, layer, neutral, accent];
}

class OutfitMoodBoard {
  final OutfitPalette palette;

  /// Best matches first.
  final List<OutfitPin> pins;

  /// Clothing or craft the place is known for.
  final List<SmartChecklistItem> localStyles;

  const OutfitMoodBoard({
    required this.palette,
    required this.pins,
    required this.localStyles,
  });

  static const _maxPins = 20;
  static const _minPins = 6;
  static const _warmTraits = {
    PlaceTrait.beach,
    PlaceTrait.hot,
    PlaceTrait.tropical,
  };

  factory OutfitMoodBoard.forTrip({
    required String destination,
    required String gender,
    required int age,
  }) {
    final places = matchChecklistPlaces(destination);
    final traits = {for (final place in places) ...place.traits};
    if (traits.isEmpty) {
      traits.addAll([PlaceTrait.city, PlaceTrait.mild]);
    }
    return OutfitMoodBoard(
      palette: _paletteFor(traits),
      pins: _pinsFor(
        traits: traits,
        regions: {
          for (final place in places)
            if (place.outfitRegion != null) place.outfitRegion!,
        },
        gender: switch (gender.trim().toLowerCase()) {
          'female' => OutfitGender.female,
          'male' => OutfitGender.male,
          _ => null,
        },
        ageGroup: AgeGroup.fromAge(age),
      ),
      localStyles: [
        for (final place in places)
          if (place.localStyle != null) place.localStyle!,
      ],
    );
  }

  static List<OutfitPin> _pinsFor({
    required Set<PlaceTrait> traits,
    required Set<OutfitRegion> regions,
    required OutfitGender? gender,
    required AgeGroup ageGroup,
  }) {
    final modest = traits.contains(PlaceTrait.modestDress) &&
        !traits.contains(PlaceTrait.beach);
    final coldOnly = traits.contains(PlaceTrait.cold) &&
        traits.intersection(_warmTraits).isEmpty;

    final wearable = _pins.where((pin) {
      final tooLight = coldOnly &&
          pin.traits.intersection(_warmTraits).isNotEmpty &&
          !pin.traits.contains(PlaceTrait.cold);
      return pin.ages.contains(ageGroup) &&
          (pin.gender == null || gender == null || pin.gender == gender) &&
          (pin.region == null || regions.contains(pin.region)) &&
          !(modest && pin.bare) &&
          !tooLight;
    }).toList();

    // Indian wear leads on temple and heritage trips, not on beach ones.
    bool leads(OutfitPin pin) =>
        pin.region != null && (pin.region != OutfitRegion.india || modest);
    int score(OutfitPin pin) =>
        pin.traits.intersection(traits).length * 2 +
        (leads(pin) ? 6 : 0) +
        (pin.gender != null ? 1 : 0);
    // Keep the original order for equal scores; List.sort is not stable.
    final order = {for (final (i, pin) in wearable.indexed) pin: i};
    wearable.sort((a, b) {
      final byScore = score(b).compareTo(score(a));
      return byScore != 0 ? byScore : order[a]!.compareTo(order[b]!);
    });

    var chosen = wearable
        .where((pin) => pin.traits.intersection(traits).isNotEmpty)
        .toList();
    if (chosen.length < _minPins) {
      chosen = wearable.take(_minPins).toList();
    }
    return _mixAccessories(chosen).take(_maxPins).toList();
  }

  /// Places one accessory after every two looks.
  static List<OutfitPin> _mixAccessories(List<OutfitPin> pins) {
    final looks = pins.where((pin) => !pin.accessory).toList();
    final accessories = pins.where((pin) => pin.accessory).toList();
    final mixed = <OutfitPin>[];
    while (looks.isNotEmpty || accessories.isNotEmpty) {
      for (var i = 0; i < 2 && looks.isNotEmpty; i++) {
        mixed.add(looks.removeAt(0));
      }
      if (accessories.isNotEmpty) {
        mixed.add(accessories.removeAt(0));
      }
    }
    return mixed;
  }

  static OutfitPalette _paletteFor(Set<PlaceTrait> traits) {
    if (traits.contains(PlaceTrait.beach)) {
      return const OutfitPalette(
        'Coral, sea and sand',
        main: Color(0xFFF28B74),
        bottom: Color(0xFF3FA7A3),
        layer: Color(0xFFFFF7E8),
        neutral: Color(0xFFD9B98A),
        accent: Color(0xFFF5C84C),
      );
    }
    if (traits.contains(PlaceTrait.cold)) {
      return const OutfitPalette(
        'Berry, navy and camel',
        main: Color(0xFFEFE3CF),
        bottom: Color(0xFF2F4058),
        layer: Color(0xFF8E3B46),
        neutral: Color(0xFF8A6246),
        accent: Color(0xFFD39A4A),
      );
    }
    if (traits.contains(PlaceTrait.wildlife)) {
      return const OutfitPalette(
        'Khaki, olive and earth',
        main: Color(0xFFD8C7A0),
        bottom: Color(0xFF7D8053),
        layer: Color(0xFFA98B5D),
        neutral: Color(0xFF6B4E37),
        accent: Color(0xFFC77B45),
      );
    }
    if (traits.contains(PlaceTrait.hot)) {
      return const OutfitPalette(
        'Terracotta, ivory and indigo',
        main: Color(0xFFF7EEDC),
        bottom: Color(0xFF3F5686),
        layer: Color(0xFFC96F4A),
        neutral: Color(0xFFB08558),
        accent: Color(0xFFE0A93B),
      );
    }
    if (traits.contains(PlaceTrait.rainy)) {
      return const OutfitPalette(
        'Moss, oat and rain yellow',
        main: Color(0xFFE9DEC8),
        bottom: Color(0xFF44566C),
        layer: Color(0xFFF0BE3C),
        neutral: Color(0xFF7A5B43),
        accent: Color(0xFF6E8F5B),
      );
    }
    if (traits.contains(PlaceTrait.tropical)) {
      return const OutfitPalette(
        'Leaf, linen and hibiscus',
        main: Color(0xFFF8F1E2),
        bottom: Color(0xFF5E9270),
        layer: Color(0xFFDD6A6A),
        neutral: Color(0xFFB98F63),
        accent: Color(0xFFF1B955),
      );
    }
    return const OutfitPalette(
      'Denim, white and red',
      main: Color(0xFFFBFAF6),
      bottom: Color(0xFF4A6A91),
      layer: Color(0xFFCDB595),
      neutral: Color(0xFF55504C),
      accent: Color(0xFFC94F4F),
    );
  }
}
