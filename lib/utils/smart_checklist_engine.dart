import 'package:irish_holiday/utils/smart_checklist_places.dart';

class SmartChecklistItem {
  final String title;
  final String reason;

  const SmartChecklistItem(this.title, this.reason);
}

enum AgeGroup {
  toddler('Toddler'),
  preschooler('Preschooler'),
  child('Child'),
  teen('Teen'),
  youngAdult('Young adult'),
  adult('Adult'),
  senior('Senior');

  final String label;

  const AgeGroup(this.label);

  static AgeGroup fromAge(int age) {
    if (age <= 2) return toddler;
    if (age <= 5) return preschooler;
    if (age <= 12) return child;
    if (age <= 17) return teen;
    if (age <= 29) return youngAdult;
    if (age <= 59) return adult;
    return senior;
  }
}

/// Builds an offline packing list from the destination, age and gender.
///
/// Place data lives in `smart_checklist_places.dart`. Each place has its own
/// items plus traits (beach, cold, ...), and the traits are combined with the
/// traveller's age group and gender here.
class SmartChecklistEngine {
  static List<SmartChecklistItem> recommend({
    required String destination,
    required String gender,
    required int age,
  }) {
    final places = matchChecklistPlaces(destination);
    final traits = {for (final place in places) ...place.traits};
    final ageGroup = AgeGroup.fromAge(age);
    final normalizedGender = gender.trim().toLowerCase();

    final items = <SmartChecklistItem>[
      ..._essentials,
      for (final place in places) ...place.items,
      if (places.isEmpty) ..._unknownPlaceItems,
      if (places.any((place) => place.international)) ..._internationalItems,
      for (final trait in traits) ...?_traitItems[trait],
      ...?_ageItems[ageGroup],
      for (final trait in traits) ...?_ageTraitItems[ageGroup]?[trait],
      ..._genderItems(normalizedGender, age),
      for (final trait in traits)
        ..._genderTraitItems(normalizedGender, age, trait),
    ];

    final unique = <String, SmartChecklistItem>{};
    for (final item in items) {
      unique.putIfAbsent(item.title.toLowerCase(), () => item);
    }
    // Young children get their own sunscreen entry instead.
    if (unique.containsKey('child-safe sunscreen')) {
      unique.remove('sunscreen');
    }
    return unique.values.toList();
  }

  static String profileSummary({
    required String destination,
    required String gender,
    required int age,
  }) {
    return '$destination • ${AgeGroup.fromAge(age).label} • $gender';
  }

  static const _essentials = [
    SmartChecklistItem('Passport / ID', 'Core identity document for travel.'),
    SmartChecklistItem(
        'Travel tickets', 'Keep transport confirmations accessible.'),
    SmartChecklistItem(
        'Phone charger', 'Essential for navigation and communication.'),
    SmartChecklistItem('Power bank', 'Useful for long travel days.'),
    SmartChecklistItem(
        'Medicine kit', 'Basic medicine support for unexpected needs.'),
    SmartChecklistItem('Wallet & cards', 'Keep payment options ready.'),
    SmartChecklistItem('Camera', 'Capture the trip memories.'),
    SmartChecklistItem('Water bottle', 'Stay hydrated while travelling.'),
  ];

  static const _unknownPlaceItems = [
    SmartChecklistItem('Local currency', 'Useful for small local purchases.'),
    SmartChecklistItem(
        'Offline city map', 'Useful when mobile data is unavailable.'),
    SmartChecklistItem(
        'Local transport pass', 'Useful for easier local travel.'),
    SmartChecklistItem(
        'Universal plug adapter', 'Useful for different sockets.'),
  ];

  static const _internationalItems = [
    SmartChecklistItem('Visa / entry documents',
        'Check the entry rules for your passport before you fly.'),
    SmartChecklistItem(
        'Universal plug adapter', 'Useful for international sockets.'),
    SmartChecklistItem(
        'Travel insurance copy', 'Useful for international travel.'),
    SmartChecklistItem('Local currency', 'Useful for small purchases.'),
    SmartChecklistItem(
        'eSIM / roaming plan', 'Set up mobile data before you leave.'),
  ];

  static const _traitItems = <PlaceTrait, List<SmartChecklistItem>>{
    PlaceTrait.beach: [
      SmartChecklistItem('Beach towel', 'Recommended for beach days.'),
      SmartChecklistItem('Swimwear', 'Useful for beach and pool activities.'),
      SmartChecklistItem('Sunscreen', 'Useful for strong coastal sun.'),
      SmartChecklistItem(
          'Waterproof phone pouch', 'Protects your phone near water.'),
      SmartChecklistItem('Beach sandals', 'Comfortable for sandy areas.'),
    ],
    PlaceTrait.tropical: [
      SmartChecklistItem(
          'Mosquito repellent', 'Recommended for humid destinations.'),
      SmartChecklistItem(
          'Light cotton clothes', 'Comfortable in humid weather.'),
      SmartChecklistItem(
          'Compact umbrella', 'Useful for sudden tropical showers.'),
    ],
    PlaceTrait.hot: [
      SmartChecklistItem('Sun hat', 'Useful for strong daytime sun.'),
      SmartChecklistItem('Sunglasses', 'Useful for bright outdoor days.'),
      SmartChecklistItem('Sunscreen', 'Helpful for outdoor sightseeing.'),
      SmartChecklistItem(
          'Oral rehydration salts', 'Helps with dehydration in the heat.'),
    ],
    PlaceTrait.cold: [
      SmartChecklistItem('Warm jacket', 'Useful in colder weather.'),
      SmartChecklistItem('Thermals', 'Useful for cold mornings and nights.'),
      SmartChecklistItem(
          'Gloves and woollen cap', 'Keeps hands and ears warm.'),
      SmartChecklistItem(
          'Lip balm and moisturiser', 'Cold air dries the skin quickly.'),
    ],
    PlaceTrait.mountain: [
      SmartChecklistItem('Trekking shoes', 'Useful for uneven terrain.'),
      SmartChecklistItem('Rain cover', 'Useful for changing weather.'),
      SmartChecklistItem(
          'Motion sickness tablets', 'Useful on winding mountain roads.'),
    ],
    PlaceTrait.highAltitude: [
      SmartChecklistItem('Altitude sickness plan',
          'Ask a doctor about prevention and plan time to acclimatise.'),
    ],
    PlaceTrait.rainy: [
      SmartChecklistItem('Raincoat', 'Rain is common here.'),
      SmartChecklistItem('Waterproof shoes', 'Keeps feet dry on wet days.'),
    ],
    PlaceTrait.mild: [
      SmartChecklistItem('Light jacket', 'Weather may change quickly.'),
    ],
    PlaceTrait.modestDress: [
      SmartChecklistItem(
          'Modest outfit', 'Needed at many religious and cultural sites.'),
    ],
    PlaceTrait.wildlife: [
      SmartChecklistItem('Binoculars', 'Useful for spotting wildlife.'),
      SmartChecklistItem(
          'Neutral-coloured clothes', 'Recommended on safari drives.'),
      SmartChecklistItem(
          'Mosquito repellent', 'Recommended around forests and water.'),
    ],
    PlaceTrait.city: [
      SmartChecklistItem(
          'Comfortable walking shoes', 'City sightseeing means long walks.'),
      SmartChecklistItem(
          'Anti-theft day bag', 'Keeps valuables safe in crowded areas.'),
      SmartChecklistItem(
          'Transit card', 'Useful for metro, bus and local trains.'),
    ],
  };

  static const _youngChildItems = [
    SmartChecklistItem(
        'Child-safe sunscreen', 'Recommended for children outdoors.'),
    SmartChecklistItem(
        'Child medicine', 'Keep age-appropriate medicine as advised.'),
    SmartChecklistItem('Snack pack', 'Useful for long travel days.'),
    SmartChecklistItem(
        'Child ID card', 'Carry a parent phone number in case you separate.'),
  ];

  static const _adultItems = [
    SmartChecklistItem('Basic first aid', 'Useful for minor travel needs.'),
    SmartChecklistItem(
        'Travel insurance copy', 'Helpful for unexpected situations.'),
  ];

  static const _ageItems = <AgeGroup, List<SmartChecklistItem>>{
    AgeGroup.toddler: [
      SmartChecklistItem('Diaper kit', 'Recommended for toddlers.'),
      SmartChecklistItem(
          'Baby wipes', 'Useful for quick cleaning while travelling.'),
      SmartChecklistItem('Baby food', 'Keep suitable food ready.'),
      SmartChecklistItem(
          'Baby medicine', 'Keep age-appropriate medicine as advised.'),
      SmartChecklistItem('Stroller', 'Useful for longer outings.'),
      SmartChecklistItem(
          'Favourite blanket or toy', 'Helps with sleep in a new place.'),
    ],
    AgeGroup.preschooler: [
      ..._youngChildItems,
      SmartChecklistItem(
          'Spare change of clothes', 'Keep one set in your hand luggage.'),
      SmartChecklistItem(
          'Picture books and crayons', 'Quiet entertainment on journeys.'),
      SmartChecklistItem('Compact stroller', 'Little legs tire quickly.'),
    ],
    AgeGroup.child: [
      ..._youngChildItems,
      SmartChecklistItem(
          'Kids activity kit', 'Useful for entertainment during travel.'),
      SmartChecklistItem(
          'Child headphones', 'Volume-limited for flights and trains.'),
    ],
    AgeGroup.teen: [
      SmartChecklistItem(
          'Student / ID card', 'Useful for verification and discounts.'),
      SmartChecklistItem('Phone backup', 'Useful for maps and communication.'),
      SmartChecklistItem(
          'Personal hygiene kit', 'Useful for longer days away.'),
      SmartChecklistItem(
          'Emergency contact card', 'Useful if your phone battery dies.'),
    ],
    AgeGroup.youngAdult: [
      ..._adultItems,
      SmartChecklistItem(
          'Student / youth card', 'May give discounts if you are eligible.'),
      SmartChecklistItem(
          'Luggage lock', 'Useful for hostels and shared transport.'),
    ],
    AgeGroup.adult: [
      ..._adultItems,
      SmartChecklistItem(
          'Document copies', 'Keep digital and paper copies separately.'),
    ],
    AgeGroup.senior: [
      SmartChecklistItem('Prescription medicines',
          'Keep regular medicines in original packs.'),
      SmartChecklistItem(
          'Doctor prescription copy', 'Useful at customs and for refills.'),
      SmartChecklistItem('Medical ID', 'Useful for emergency details.'),
      SmartChecklistItem('Mobility support', 'Consider walking aid if needed.'),
      SmartChecklistItem('Compression socks',
          'Useful for long journeys if medically suitable.'),
      SmartChecklistItem(
          'Spare reading glasses', 'Hard to replace while travelling.'),
      SmartChecklistItem(
          'Travel insurance copy', 'Check that it covers existing conditions.'),
    ],
  };

  static const _youngChildTraitItems = <PlaceTrait, List<SmartChecklistItem>>{
    PlaceTrait.beach: [
      SmartChecklistItem(
          'Child life jacket', 'Extra safety near water, with supervision.'),
      SmartChecklistItem('Sand toys', 'Easy beach entertainment.'),
      SmartChecklistItem(
          'UV swim shirt', 'Protects young skin from strong sun.'),
    ],
    PlaceTrait.cold: [
      SmartChecklistItem(
          'Spare gloves and socks', 'Children get wet and cold quickly.'),
    ],
    PlaceTrait.rainy: [
      SmartChecklistItem('Kids rain boots', 'Keeps small feet dry in puddles.'),
    ],
    PlaceTrait.wildlife: [
      SmartChecklistItem(
          'Kids binoculars', 'Keeps children engaged on drives.'),
    ],
  };

  static const _ageTraitItems =
      <AgeGroup, Map<PlaceTrait, List<SmartChecklistItem>>>{
    AgeGroup.toddler: {
      PlaceTrait.beach: [
        SmartChecklistItem('Swim diapers', 'Needed for pool and sea time.'),
        SmartChecklistItem(
            'Baby sun tent', 'Keeps toddlers shaded on the beach.'),
      ],
      PlaceTrait.hot: [
        SmartChecklistItem(
            'Stroller sun shade', 'Protects toddlers from direct sun.'),
      ],
      PlaceTrait.tropical: [
        SmartChecklistItem(
            'Stroller mosquito net', 'Protects without skin repellent.'),
      ],
      PlaceTrait.cold: [
        SmartChecklistItem('Baby snowsuit', 'Toddlers lose heat quickly.'),
      ],
      PlaceTrait.mountain: [
        SmartChecklistItem(
            'Baby carrier', 'Strollers are difficult on hilly paths.'),
      ],
      PlaceTrait.rainy: [
        SmartChecklistItem(
            'Stroller rain cover', 'Keeps toddlers dry outdoors.'),
      ],
      PlaceTrait.highAltitude: [
        SmartChecklistItem('Paediatrician advice',
            'Ask before taking a toddler to high altitude.'),
      ],
    },
    AgeGroup.preschooler: _youngChildTraitItems,
    AgeGroup.child: _youngChildTraitItems,
    AgeGroup.teen: {
      PlaceTrait.beach: [
        SmartChecklistItem('Snorkel mask', 'Good for supervised water fun.'),
      ],
      PlaceTrait.mountain: [
        SmartChecklistItem('Day backpack', 'Carry your own layers and water.'),
      ],
    },
    AgeGroup.youngAdult: {
      PlaceTrait.beach: [
        SmartChecklistItem(
            'Dry bag', 'Useful for water sports and boat trips.'),
      ],
      PlaceTrait.mountain: [
        SmartChecklistItem('Head torch', 'Useful for early treks and camps.'),
      ],
    },
    AgeGroup.adult: {
      PlaceTrait.beach: [
        SmartChecklistItem(
            'Dry bag', 'Useful for water sports and boat trips.'),
      ],
      PlaceTrait.mountain: [
        SmartChecklistItem(
            'Knee support', 'Helpful on long descents if you need it.'),
      ],
    },
    AgeGroup.senior: {
      PlaceTrait.beach: [
        SmartChecklistItem(
            'Non-slip water shoes', 'Safer on wet and uneven surfaces.'),
      ],
      PlaceTrait.hot: [
        SmartChecklistItem(
            'Handheld fan', 'Heat can be harder on older travellers.'),
      ],
      PlaceTrait.cold: [
        SmartChecklistItem('Heat packs', 'Helps stiff joints in cold weather.'),
      ],
      PlaceTrait.mountain: [
        SmartChecklistItem('Walking poles', 'Adds stability on steep paths.'),
      ],
      PlaceTrait.highAltitude: [
        SmartChecklistItem('Medical fitness check',
            'See a doctor before travelling to high altitude.'),
      ],
      PlaceTrait.city: [
        SmartChecklistItem(
            'Foldable seat cane', 'Useful in queues and on long walks.'),
      ],
    },
  };

  static List<SmartChecklistItem> _genderItems(String gender, int age) {
    if (age < 10) return const [];
    if (gender == 'female') {
      return [
        if (age <= 55)
          const SmartChecklistItem(
              'Menstrual care kit', 'Carry extra; brands vary by place.'),
        const SmartChecklistItem(
            'Feminine hygiene essentials', 'Helpful for long travel days.'),
      ];
    }
    if (gender == 'male') {
      return [
        if (age >= 16)
          const SmartChecklistItem(
              'Shaving kit', 'Pack blades in checked luggage.'),
      ];
    }
    return const [
      SmartChecklistItem(
          'Personal care kit', 'A flexible personal-care recommendation.'),
    ];
  }

  static List<SmartChecklistItem> _genderTraitItems(
    String gender,
    int age,
    PlaceTrait trait,
  ) {
    if (age < 10) return const [];
    return switch ((gender, trait)) {
      ('female', PlaceTrait.modestDress) => const [
          SmartChecklistItem('Headscarf or shawl',
              'Covers hair or shoulders where religious sites ask for it.'),
        ],
      ('female', PlaceTrait.beach) => const [
          SmartChecklistItem(
              'Sarong or cover-up', 'Handy between the beach and cafes.'),
        ],
      ('male', PlaceTrait.modestDress) => const [
          SmartChecklistItem('Long trousers',
              'Shorts are not accepted at many religious sites.'),
        ],
      ('male', PlaceTrait.beach) => const [
          SmartChecklistItem(
              'Quick-dry T-shirt', 'Handy between the beach and cafes.'),
        ],
      (_, PlaceTrait.modestDress) => const [
          SmartChecklistItem('Light scarf',
              'Covers shoulders or head where religious sites ask for it.'),
        ],
      _ => const [],
    };
  }
}
