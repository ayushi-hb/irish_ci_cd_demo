import 'dart:ui';

import 'package:irish_holiday/utils/smart_checklist_engine.dart';
import 'package:irish_holiday/utils/smart_checklist_places.dart';

/// Clothing shapes that the mood board widget knows how to draw.
enum Garment {
  top,
  longTop,
  dress,
  trousers,
  shorts,
  skirt,
  jacket,
  swimwear,
  shoes,
  sandals,
  boots,
  hat,
  beanie,
  gloves,
  sunglasses,
  scarf,
  bag,
  umbrella,
}

class OutfitPiece {
  final String label;
  final Garment garment;
  final Color color;

  const OutfitPiece(this.label, this.garment, this.color);
}

class OutfitLook {
  final String title;
  final String note;
  final List<OutfitPiece> pieces;

  const OutfitLook(this.title, this.note, this.pieces);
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
  final List<OutfitLook> looks;

  /// Clothing or craft the place is known for.
  final List<SmartChecklistItem> localStyles;

  const OutfitMoodBoard({
    required this.palette,
    required this.looks,
    required this.localStyles,
  });

  static const _maxLooks = 4;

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
    final palette = _paletteFor(traits);
    final stylist = _Stylist(
      palette: palette,
      traits: traits,
      gender: gender.trim().toLowerCase(),
      ageGroup: AgeGroup.fromAge(age),
    );
    return OutfitMoodBoard(
      palette: palette,
      looks: [
        for (final trait in _lookOrder)
          if (traits.contains(trait)) stylist.look(trait),
      ].nonNulls.take(_maxLooks).toList(),
      localStyles: [
        for (final place in places)
          if (place.localStyle != null) place.localStyle!,
      ],
    );
  }

  static const _lookOrder = [
    PlaceTrait.beach,
    PlaceTrait.modestDress,
    PlaceTrait.mountain,
    PlaceTrait.cold,
    PlaceTrait.wildlife,
    PlaceTrait.hot,
    PlaceTrait.rainy,
    PlaceTrait.city,
    PlaceTrait.tropical,
    PlaceTrait.mild,
  ];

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

class _Stylist {
  final OutfitPalette palette;
  final Set<PlaceTrait> traits;
  final bool feminine;
  final bool masculine;
  final AgeGroup ageGroup;

  _Stylist({
    required this.palette,
    required this.traits,
    required String gender,
    required this.ageGroup,
  })  : feminine = gender == 'female',
        masculine = gender == 'male';

  bool get _little =>
      ageGroup == AgeGroup.toddler || ageGroup == AgeGroup.preschooler;
  bool get _kid => _little || ageGroup == AgeGroup.child;
  bool get _senior => ageGroup == AgeGroup.senior;
  bool get _young =>
      ageGroup == AgeGroup.teen || ageGroup == AgeGroup.youngAdult;
  bool get _chilly =>
      traits.contains(PlaceTrait.cold) ||
      traits.contains(PlaceTrait.mild) ||
      traits.contains(PlaceTrait.rainy);

  /// Picks a value by age: young children, older children, teens and young
  /// adults, adults, then seniors.
  T _byAge<T>(T little, T child, T young, T adult, T senior) {
    if (_little) return little;
    if (_kid) return child;
    if (_young) return young;
    return _senior ? senior : adult;
  }

  T _byGender<T>(T female, T male, T neutral) =>
      feminine ? female : (masculine ? male : neutral);

  OutfitPiece _main(String label, Garment garment) =>
      OutfitPiece(label, garment, palette.main);
  OutfitPiece _bottom(String label, Garment garment) =>
      OutfitPiece(label, garment, palette.bottom);
  OutfitPiece _layer(String label, Garment garment) =>
      OutfitPiece(label, garment, palette.layer);
  OutfitPiece _neutral(String label, Garment garment) =>
      OutfitPiece(label, garment, palette.neutral);
  OutfitPiece _accent(String label, Garment garment) =>
      OutfitPiece(label, garment, palette.accent);

  OutfitPiece get _walkingShoes => _neutral(
        _byAge('Soft-sole shoes', 'Velcro trainers', 'Chunky sneakers',
            'Walking sneakers', 'Cushioned shoes'),
        Garment.shoes,
      );

  OutfitPiece get _bag => _accent(
        _byAge('Snack backpack', 'Mini backpack', 'Belt bag', 'Crossbody bag',
            'Light crossbody'),
        Garment.bag,
      );

  OutfitLook? look(PlaceTrait trait) => switch (trait) {
        PlaceTrait.beach => _beach(),
        PlaceTrait.modestDress => _modest(),
        PlaceTrait.mountain => _mountain(),
        PlaceTrait.cold => _cold(),
        PlaceTrait.wildlife => _wildlife(),
        PlaceTrait.hot => _hot(),
        PlaceTrait.rainy => _rainy(),
        PlaceTrait.city => _city(),
        PlaceTrait.tropical => _tropical(),
        PlaceTrait.mild => _mild(),
        PlaceTrait.highAltitude => null,
      };

  OutfitLook _beach() => OutfitLook(
        'Beach day',
        _kid ? 'Covered up and easy to rinse.' : 'Light, quick-dry layers.',
        [
          _main(
            _kid
                ? 'UV swim suit'
                : _byGender('Swimsuit', 'Swim top', 'Swim set'),
            Garment.swimwear,
          ),
          _bottom(
            _byAge('Soft shorts', 'Quick-dry shorts', 'Board shorts',
                'Linen shorts', 'Long linen shorts'),
            Garment.shorts,
          ),
          _layer(
            _kid
                ? 'Loose cotton tee'
                : _byGender(
                    'Linen cover-up', 'Open linen shirt', 'Loose linen shirt'),
            !_kid && feminine ? Garment.longTop : Garment.top,
          ),
          _neutral(
            _byAge('Strap sandals', 'Strap sandals', 'Slides', 'Beach sandals',
                'Non-slip sandals'),
            Garment.sandals,
          ),
          _neutral(_kid ? 'Neck-flap sun hat' : 'Straw hat', Garment.hat),
          _accent('Sunglasses', Garment.sunglasses),
        ],
      );

  OutfitLook _modest() {
    final cold = traits.contains(PlaceTrait.cold);
    return OutfitLook(
      'Cultural visit',
      'Shoulders and knees covered.',
      [
        _main(
          _kid
              ? 'Cotton kurta or long tee'
              : _byGender(
                  'Long tunic', 'Collared shirt or kurta', 'Long loose top'),
          _byGender(Garment.longTop, _kid ? Garment.longTop : Garment.top,
              Garment.longTop),
        ),
        _bottom(
          _byAge('Soft leggings', 'Cotton trousers', 'Wide-leg trousers',
              'Loose trousers', 'Elastic-waist trousers'),
          Garment.trousers,
        ),
        if (!_kid)
          _layer(
            _byGender('Headscarf or shawl', 'Light scarf', 'Light scarf'),
            Garment.scarf,
          ),
        if (cold) _layer('Warm jacket', Garment.jacket),
        _neutral(
          _byAge('Velcro shoes', 'Velcro shoes', 'Slip-on shoes',
              'Slip-on shoes', 'Easy slip-ons'),
          Garment.shoes,
        ),
        _bag,
      ],
    );
  }

  OutfitLook _mountain() => OutfitLook(
        _kid || _senior ? 'Gentle hill walk' : 'Trek day',
        'Layers you can add or take off.',
        [
          _main(_kid ? 'Long-sleeve tee' : 'Breathable base layer',
              Garment.longTop),
          _bottom(
            _byAge('Stretch joggers', 'Stretch joggers', 'Cargo trousers',
                'Trek trousers', 'Stretch trek trousers'),
            Garment.trousers,
          ),
          _layer(_kid ? 'Zip fleece' : 'Windproof jacket', Garment.jacket),
          _neutral(
            _byAge('Grippy shoes', 'Kids hiking boots', 'Hiking boots',
                'Hiking boots', 'Ankle-support boots'),
            Garment.boots,
          ),
          _accent(_kid ? 'Mini backpack' : 'Day backpack', Garment.bag),
          _accent('UV sunglasses', Garment.sunglasses),
        ],
      );

  OutfitLook _cold() => OutfitLook(
        'Cosy cold day',
        'Warm base, warm middle, windproof outside.',
        [
          _layer(
            _byAge('Padded snowsuit', 'Puffer jacket', 'Cropped puffer',
                'Wool or down coat', 'Light down coat'),
            Garment.jacket,
          ),
          _main(
            !_kid && feminine ? 'Long knit jumper' : 'Knit jumper',
            Garment.longTop,
          ),
          _bottom(_kid ? 'Lined trousers' : 'Thermal-lined trousers',
              Garment.trousers),
          _neutral(
              _senior ? 'Non-slip warm boots' : 'Warm boots', Garment.boots),
          _accent(_kid ? 'Bobble hat' : 'Woollen cap', Garment.beanie),
          _accent(_little ? 'Mittens' : 'Gloves', Garment.gloves),
        ],
      );

  OutfitLook _wildlife() => OutfitLook(
        'Safari and nature drive',
        'Earthy tones and covered skin.',
        [
          _main('Long-sleeve shirt', Garment.longTop),
          _bottom(
              _kid ? 'Soft long trousers' : 'Cargo trousers', Garment.trousers),
          _layer('Light jacket', Garment.jacket),
          _neutral('Wide-brim hat', Garment.hat),
          _neutral(_senior ? 'Cushioned boots' : 'Closed ankle boots',
              Garment.boots),
          _bag,
        ],
      );

  OutfitLook _hot() => OutfitLook(
        'Sunny sightseeing',
        'Loose, breathable and sun-smart.',
        [
          if (feminine)
            _layer(_kid ? 'Cotton dress' : 'Cotton maxi dress', Garment.dress)
          else
            _main(_kid ? 'Cotton tee' : 'Linen shirt', Garment.top),
          if (!feminine)
            _bottom(_kid ? 'Cotton shorts' : 'Linen trousers',
                _kid ? Garment.shorts : Garment.trousers),
          _main('Light cover layer', Garment.longTop),
          _neutral('Sun hat', Garment.hat),
          _accent('Sunglasses', Garment.sunglasses),
          _neutral(
            _senior ? 'Supportive sandals' : 'Walking sandals',
            Garment.sandals,
          ),
          if (feminine) _bag,
        ],
      );

  OutfitLook _rainy() => OutfitLook(
        'Rainy day out',
        'Stay dry without losing colour.',
        [
          _layer(_kid ? 'Bright raincoat' : 'Hooded raincoat', Garment.jacket),
          _main(
            traits.contains(PlaceTrait.tropical)
                ? 'Quick-dry top'
                : 'Knit jumper',
            Garment.longTop,
          ),
          _bottom('Quick-dry trousers', Garment.trousers),
          _neutral(
            _byAge('Rain boots', 'Rain boots', 'Waterproof boots',
                'Waterproof boots', 'Non-slip rain boots'),
            Garment.boots,
          ),
          _accent(
              _kid ? 'Kids umbrella' : 'Compact umbrella', Garment.umbrella),
          if (!_kid) _accent('Waterproof bag', Garment.bag),
        ],
      );

  OutfitLook _city() => OutfitLook(
        'City explorer',
        _young ? 'Relaxed and photo-ready.' : 'Smart, comfy, all-day wear.',
        [
          _main(
            _byAge(
                'Soft cotton tee',
                'Graphic tee',
                'Oversized tee',
                _byGender('Relaxed blouse', 'Polo shirt', 'Relaxed shirt'),
                _byGender('Soft blouse', 'Polo shirt', 'Soft shirt')),
            Garment.top,
          ),
          if (feminine && !_senior)
            _bottom(_kid ? 'Twirly skirt' : 'Midi skirt', Garment.skirt)
          else
            _bottom(
              _byAge('Soft joggers', 'Easy joggers', 'Loose jeans', 'Chinos',
                  'Stretch trousers'),
              Garment.trousers,
            ),
          _layer(
            _chilly
                ? (_young ? 'Denim-style jacket' : 'Light jacket')
                : 'Thin indoor layer',
            Garment.jacket,
          ),
          _walkingShoes,
          _bag,
          _accent('Sunglasses', Garment.sunglasses),
        ],
      );

  OutfitLook _tropical() => OutfitLook(
        'Warm evening out',
        'Airy fabrics with light cover for mosquitoes.',
        [
          if (feminine)
            _layer(_kid ? 'Cotton dress' : 'Flowy long dress', Garment.dress)
          else
            _layer(_kid ? 'Printed tee' : 'Printed linen shirt', Garment.top),
          if (!feminine) _bottom('Light trousers', Garment.trousers),
          _main('Thin long-sleeve layer', Garment.longTop),
          _neutral(_senior ? 'Supportive sandals' : 'Strap sandals',
              Garment.sandals),
          _bag,
          _accent('Compact umbrella', Garment.umbrella),
        ],
      );

  OutfitLook _mild() => OutfitLook(
        'Easy layers',
        'For cool mornings and sunny afternoons.',
        [
          _main('Cotton top', Garment.top),
          _layer(_senior ? 'Soft cardigan' : 'Light jacket', Garment.jacket),
          _bottom(_kid ? 'Soft joggers' : 'Comfy trousers', Garment.trousers),
          _accent('Light scarf', Garment.scarf),
          _walkingShoes,
          _bag,
        ],
      );
}
