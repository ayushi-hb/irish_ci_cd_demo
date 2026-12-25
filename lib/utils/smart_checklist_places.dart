import 'package:irish_holiday/utils/outfit_mood_board.dart';
import 'package:irish_holiday/utils/smart_checklist_engine.dart';

enum PlaceTrait {
  beach,
  tropical,
  hot,
  cold,
  mountain,
  highAltitude,
  rainy,
  mild,
  modestDress,
  wildlife,
  city,
}

class ChecklistPlace {
  /// Lowercase names, matched as whole words in the typed destination.
  final List<String> keywords;
  final Set<PlaceTrait> traits;
  final List<SmartChecklistItem> items;
  final bool international;

  /// Clothing or craft the place is known for, shown on the outfit board.
  final SmartChecklistItem? localStyle;
  final OutfitRegion? outfitRegion;

  const ChecklistPlace(
    this.keywords,
    this.traits, {
    this.items = const [],
    this.international = false,
    this.localStyle,
    this.outfitRegion,
  });
}

/// Every known place named in [destination], so "Delhi and Goa" returns both.
List<ChecklistPlace> matchChecklistPlaces(String destination) {
  final text = destination.toLowerCase();
  return [
    for (final place in _places)
      if (place.keywords.any(
        (name) => RegExp('\\b${RegExp.escape(name)}\\b').hasMatch(text),
      ))
        place,
  ];
}

const _places = <ChecklistPlace>[
  // India
  ChecklistPlace(
    ['goa'],
    {PlaceTrait.beach, PlaceTrait.tropical},
    outfitRegion: OutfitRegion.india,
    localStyle: SmartChecklistItem(
        'Linen and bright prints', 'Easy for beach shacks and markets.'),
    items: [
      SmartChecklistItem(
          'Driving licence', 'Needed to rent a scooter or car in Goa.'),
    ],
  ),
  ChecklistPlace(
    ['kerala', 'munnar', 'kochi', 'cochin', 'alleppey', 'alappuzha', 'wayanad'],
    {PlaceTrait.tropical, PlaceTrait.rainy, PlaceTrait.modestDress},
    outfitRegion: OutfitRegion.india,
    localStyle:
        SmartChecklistItem('Kasavu cotton', 'Cream cotton with a gold border.'),
    items: [
      SmartChecklistItem(
          'Waterproof bag', 'Useful for rain and backwater boat trips.'),
    ],
  ),
  ChecklistPlace(
    [
      'rajasthan',
      'jaipur',
      'udaipur',
      'jodhpur',
      'jaisalmer',
      'pushkar',
    ],
    {PlaceTrait.hot, PlaceTrait.modestDress},
    outfitRegion: OutfitRegion.india,
    localStyle: SmartChecklistItem(
        'Bandhani and mojari', 'Tie-dye scarves and embroidered shoes.'),
    items: [
      SmartChecklistItem(
          'Dust mask or scarf', 'Useful on desert safaris and dusty roads.'),
      SmartChecklistItem(
          'Warm layer for nights', 'Desert nights get cold in winter.'),
    ],
  ),
  ChecklistPlace(
    ['gujarat', 'ahmedabad', 'kutch', 'dwarka', 'somnath', 'gir'],
    {PlaceTrait.hot, PlaceTrait.modestDress},
    outfitRegion: OutfitRegion.india,
    localStyle: SmartChecklistItem(
        'Kutch embroidery', 'Mirror-work jackets, scarves and bags.'),
    items: [
      SmartChecklistItem('Site permits / bookings',
          'Check in advance for the White Rann and Gir safari.'),
    ],
  ),
  ChecklistPlace(
    ['delhi', 'agra', 'taj mahal'],
    {PlaceTrait.city, PlaceTrait.modestDress},
    outfitRegion: OutfitRegion.india,
    items: [
      SmartChecklistItem(
          'Pollution mask', 'Air quality can be poor, mainly in winter.'),
      SmartChecklistItem(
          'Monument tickets', 'Book online to skip long queues.'),
    ],
  ),
  ChecklistPlace(
    ['mumbai', 'bombay'],
    {PlaceTrait.city, PlaceTrait.tropical},
    outfitRegion: OutfitRegion.india,
  ),
  ChecklistPlace(
    ['bengaluru', 'bangalore', 'hyderabad', 'pune', 'chennai', 'kolkata'],
    {PlaceTrait.city},
    outfitRegion: OutfitRegion.india,
  ),
  ChecklistPlace(
    ['varanasi', 'ayodhya', 'amritsar', 'tirupati', 'puri', 'shirdi'],
    {PlaceTrait.modestDress},
    outfitRegion: OutfitRegion.india,
    localStyle: SmartChecklistItem(
        'Handwoven silk', 'Look for Banarasi and temple-town weaves.'),
    items: [
      SmartChecklistItem('Darshan booking / ID',
          'Some temples ask for a booking and photo ID.'),
      SmartChecklistItem(
          'Easy slip-on footwear', 'You will remove shoes often.'),
    ],
  ),
  ChecklistPlace(
    ['kedarnath', 'badrinath', 'char dham', 'gangotri', 'yamunotri'],
    {
      PlaceTrait.cold,
      PlaceTrait.mountain,
      PlaceTrait.highAltitude,
      PlaceTrait.modestDress,
    },
    outfitRegion: OutfitRegion.india,
    items: [
      SmartChecklistItem(
          'Yatra registration', 'Check registration rules before you travel.'),
    ],
  ),
  ChecklistPlace(
    ['uttarakhand', 'rishikesh', 'haridwar', 'mussoorie', 'nainital'],
    {PlaceTrait.mountain, PlaceTrait.mild, PlaceTrait.modestDress},
    outfitRegion: OutfitRegion.india,
    items: [
      SmartChecklistItem(
          'Quick-dry clothes', 'Useful for rafting and river bathing.'),
    ],
  ),
  ChecklistPlace(
    ['himachal', 'manali', 'shimla', 'dharamshala', 'kasol'],
    {PlaceTrait.cold, PlaceTrait.mountain},
    outfitRegion: OutfitRegion.india,
    localStyle: SmartChecklistItem(
        'Kullu shawl', 'Warm wool with bright geometric borders.'),
  ),
  ChecklistPlace(
    ['spiti', 'ladakh', 'leh'],
    {PlaceTrait.cold, PlaceTrait.mountain, PlaceTrait.highAltitude},
    outfitRegion: OutfitRegion.india,
    items: [
      SmartChecklistItem(
          'Area permits', 'Check permit rules for restricted border areas.'),
      SmartChecklistItem(
          'Extra cash', 'ATMs and card payments are unreliable here.'),
      SmartChecklistItem(
          'UV sunglasses', 'Sun is much stronger at high altitude.'),
    ],
  ),
  ChecklistPlace(
    ['kashmir', 'srinagar', 'gulmarg', 'pahalgam'],
    {PlaceTrait.cold, PlaceTrait.mountain, PlaceTrait.modestDress},
    outfitRegion: OutfitRegion.india,
    localStyle: SmartChecklistItem(
        'Pheran and pashmina', 'A loose wool robe and fine warm shawls.'),
    items: [
      SmartChecklistItem('Working SIM card',
          'Prepaid SIMs from other states may not work here.'),
    ],
  ),
  ChecklistPlace(
    ['sikkim', 'gangtok', 'darjeeling'],
    {PlaceTrait.cold, PlaceTrait.mountain},
    outfitRegion: OutfitRegion.india,
    items: [
      SmartChecklistItem(
          'Passport-size photos', 'Often needed for area permits.'),
    ],
  ),
  ChecklistPlace(
    ['meghalaya', 'shillong', 'cherrapunji', 'assam', 'kaziranga'],
    {PlaceTrait.rainy, PlaceTrait.wildlife, PlaceTrait.mountain},
    outfitRegion: OutfitRegion.india,
  ),
  ChecklistPlace(
    ['andaman', 'havelock', 'port blair', 'lakshadweep'],
    {PlaceTrait.beach, PlaceTrait.tropical},
    outfitRegion: OutfitRegion.india,
    items: [
      SmartChecklistItem('Ferry tickets', 'Book island transfers in advance.'),
      SmartChecklistItem('Extra cash', 'ATMs are limited on small islands.'),
    ],
  ),
  ChecklistPlace(
    ['ooty', 'kodaikanal', 'coorg'],
    {PlaceTrait.mountain, PlaceTrait.mild, PlaceTrait.rainy},
    outfitRegion: OutfitRegion.india,
  ),

  // Middle East and Africa
  ChecklistPlace(
    ['dubai', 'abu dhabi', 'uae', 'sharjah'],
    {PlaceTrait.hot, PlaceTrait.city, PlaceTrait.modestDress},
    international: true,
    items: [
      SmartChecklistItem(
          'Universal plug adapter', 'The UAE mainly uses type G sockets.'),
      SmartChecklistItem('Light indoor layer',
          'Malls and the metro are strongly air-conditioned.'),
      SmartChecklistItem('Medicine approval check',
          'Some common medicines are restricted in the UAE.'),
    ],
  ),
  ChecklistPlace(
    ['saudi', 'saudi arabia', 'mecca', 'makkah', 'medina', 'madinah'],
    {PlaceTrait.hot, PlaceTrait.modestDress},
    international: true,
  ),
  ChecklistPlace(
    ['turkey', 'turkiye', 'istanbul', 'cappadocia'],
    {PlaceTrait.city, PlaceTrait.mild, PlaceTrait.modestDress},
    international: true,
  ),
  ChecklistPlace(
    ['egypt', 'cairo', 'luxor'],
    {PlaceTrait.hot, PlaceTrait.modestDress},
    international: true,
  ),
  ChecklistPlace(
    ['kenya', 'tanzania', 'masai mara', 'serengeti', 'south africa'],
    {PlaceTrait.hot, PlaceTrait.wildlife},
    international: true,
    items: [
      SmartChecklistItem('Vaccination records',
          'Ask a travel clinic about yellow fever and malaria.'),
    ],
  ),

  // Asia and islands
  ChecklistPlace(
    ['singapore'],
    {PlaceTrait.tropical, PlaceTrait.city},
    international: true,
    items: [
      SmartChecklistItem(
          'Universal plug adapter', 'Singapore uses type G sockets.'),
      SmartChecklistItem('Customs rules check',
          'Vapes and most chewing gum are not allowed in.'),
    ],
  ),
  ChecklistPlace(
    ['malaysia', 'kuala lumpur', 'langkawi'],
    {PlaceTrait.tropical, PlaceTrait.city, PlaceTrait.modestDress},
    international: true,
    items: [
      SmartChecklistItem(
          'Universal plug adapter', 'Malaysia uses type G sockets.'),
    ],
  ),
  ChecklistPlace(
    ['phuket', 'krabi', 'pattaya', 'koh samui', 'thailand'],
    {PlaceTrait.beach, PlaceTrait.tropical, PlaceTrait.modestDress},
    international: true,
    items: [
      SmartChecklistItem(
          'Customs rules check', 'Vapes are banned in Thailand.'),
    ],
  ),
  ChecklistPlace(
    ['bangkok', 'chiang mai'],
    {PlaceTrait.city, PlaceTrait.tropical, PlaceTrait.modestDress},
    international: true,
  ),
  ChecklistPlace(
    ['bali', 'indonesia'],
    {PlaceTrait.beach, PlaceTrait.tropical, PlaceTrait.modestDress},
    localStyle: SmartChecklistItem(
        'Sarong and sash', 'Often required to enter Balinese temples.'),
    international: true,
    items: [
      SmartChecklistItem('International driving permit',
          'Needed to ride a scooter legally in Bali.'),
    ],
  ),
  ChecklistPlace(
    ['vietnam', 'hanoi', 'cambodia'],
    {PlaceTrait.tropical, PlaceTrait.city, PlaceTrait.modestDress},
    international: true,
  ),
  ChecklistPlace(
    ['maldives', 'mauritius', 'seychelles'],
    {PlaceTrait.beach, PlaceTrait.tropical},
    international: true,
    items: [
      SmartChecklistItem(
          'Reef-safe sunscreen', 'Protects coral while you snorkel.'),
      SmartChecklistItem(
          'Resort transfer details', 'Boats and seaplanes need pre-booking.'),
    ],
  ),
  ChecklistPlace(
    ['sri lanka', 'colombo', 'kandy'],
    {PlaceTrait.beach, PlaceTrait.tropical, PlaceTrait.modestDress},
    international: true,
  ),
  ChecklistPlace(
    ['nepal', 'kathmandu', 'pokhara', 'bhutan', 'paro', 'thimphu'],
    {PlaceTrait.cold, PlaceTrait.mountain, PlaceTrait.modestDress},
    international: true,
    items: [
      SmartChecklistItem(
          'Trekking or entry permits', 'Check which permits your route needs.'),
    ],
  ),
  ChecklistPlace(
    ['japan', 'tokyo', 'kyoto', 'osaka'],
    {PlaceTrait.city, PlaceTrait.mild},
    outfitRegion: OutfitRegion.japan,
    localStyle: SmartChecklistItem(
        'Yukata', 'A light cotton robe, easy to rent for a day.'),
    international: true,
    items: [
      SmartChecklistItem(
          'Universal plug adapter', 'Japan uses type A sockets at 100 V.'),
      SmartChecklistItem(
          'Easy slip-on footwear', 'Shoes come off in temples and many inns.'),
    ],
  ),

  // Ireland, UK and Europe
  ChecklistPlace(
    ['dublin', 'belfast'],
    {PlaceTrait.city, PlaceTrait.rainy, PlaceTrait.mild},
    international: true,
    items: [
      SmartChecklistItem('Universal plug adapter',
          'Ireland and Northern Ireland use type G sockets.'),
    ],
  ),
  ChecklistPlace(
    [
      'ireland',
      'galway',
      'cork',
      'kerry',
      'killarney',
      'donegal',
      'cliffs of moher',
      'connemara',
    ],
    {PlaceTrait.rainy, PlaceTrait.mild},
    localStyle: SmartChecklistItem(
        'Aran knit', 'A cabled wool jumper from the Aran Islands.'),
    international: true,
    items: [
      SmartChecklistItem(
          'Universal plug adapter', 'Ireland uses type G sockets.'),
      SmartChecklistItem(
          'Windproof layer', 'The Atlantic coast is windy even in summer.'),
      SmartChecklistItem(
          'Walking boots', 'Cliff and bog paths are often muddy.'),
      SmartChecklistItem(
          'Driving licence', 'Useful for touring rural Ireland by car.'),
    ],
  ),
  ChecklistPlace(
    ['uk', 'london', 'england', 'scotland', 'edinburgh', 'wales'],
    {PlaceTrait.city, PlaceTrait.rainy, PlaceTrait.mild},
    outfitRegion: OutfitRegion.uk,
    localStyle: SmartChecklistItem(
        'Tweed and tartan', 'Classic wool layers, great in Scotland.'),
    international: true,
    items: [
      SmartChecklistItem(
          'Universal plug adapter', 'The UK uses type G sockets.'),
    ],
  ),
  ChecklistPlace(
    ['switzerland', 'zurich', 'interlaken', 'zermatt', 'austria'],
    {PlaceTrait.cold, PlaceTrait.mountain},
    international: true,
    items: [
      SmartChecklistItem(
          'Rail pass', 'Compare passes before buying single tickets.'),
    ],
  ),
  ChecklistPlace(
    ['iceland', 'reykjavik', 'norway', 'finland', 'lapland', 'sweden'],
    {PlaceTrait.cold, PlaceTrait.rainy},
    international: true,
    items: [
      SmartChecklistItem(
          'Sleep mask', 'Summer nights stay light in the far north.'),
    ],
  ),
  ChecklistPlace(
    ['italy', 'rome', 'venice', 'florence', 'vatican'],
    {PlaceTrait.city, PlaceTrait.mild, PlaceTrait.modestDress},
    international: true,
    items: [
      SmartChecklistItem(
          'Museum tickets', 'Popular sights often sell out in advance.'),
    ],
  ),
  ChecklistPlace(
    ['paris', 'france', 'amsterdam', 'netherlands', 'germany', 'berlin'],
    {PlaceTrait.city, PlaceTrait.mild},
    international: true,
    items: [
      SmartChecklistItem(
          'Museum tickets', 'Popular sights often sell out in advance.'),
    ],
  ),
  ChecklistPlace(
    ['spain', 'barcelona', 'greece', 'santorini', 'portugal', 'lisbon'],
    {PlaceTrait.beach, PlaceTrait.hot, PlaceTrait.city},
    international: true,
  ),
  ChecklistPlace(
    ['europe'],
    {PlaceTrait.city, PlaceTrait.mild},
    international: true,
  ),

  // Americas and Oceania
  ChecklistPlace(
    ['usa', 'united states', 'america', 'new york', 'california', 'canada'],
    {PlaceTrait.city, PlaceTrait.mild},
    international: true,
    items: [
      SmartChecklistItem('Universal plug adapter',
          'The US and Canada use type A/B sockets at 120 V.'),
    ],
  ),
  ChecklistPlace(
    ['australia', 'sydney', 'melbourne', 'new zealand'],
    {PlaceTrait.beach, PlaceTrait.hot, PlaceTrait.city},
    international: true,
    items: [
      SmartChecklistItem('Universal plug adapter',
          'Australia and New Zealand use type I sockets.'),
      SmartChecklistItem('Biosecurity check',
          'Declare food, plants and muddy boots on arrival.'),
    ],
  ),

  // Generic words
  ChecklistPlace(
    ['mountain', 'mountains', 'hill station'],
    {PlaceTrait.cold, PlaceTrait.mountain},
  ),
  ChecklistPlace(['beach', 'island'], {PlaceTrait.beach}),
  ChecklistPlace(['desert'], {PlaceTrait.hot}),
  ChecklistPlace(['safari', 'jungle'], {PlaceTrait.wildlife}),
];
