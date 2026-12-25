import 'dart:convert';

import 'package:path/path.dart';
import 'package:irish_holiday/utils/smart_checklist_engine.dart';
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();
  static Database? _database;

  Future<Database> get database async {
    return _database ??= await _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'irish_holiday.db');
    return openDatabase(
      path,
      version: 6,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE hotel_inquiries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            hotel_name TEXT,
            client_name TEXT,
            destination TEXT,
            check_in_date TEXT,
            check_out_date TEXT,
            no_of_rooms TEXT,
            no_of_adults TEXT,
            no_of_children TEXT,
            no_of_infants TEXT,
            meal_plan TEXT,
            hotel_type TEXT,
            budget TEXT,
            rate_per_couple TEXT,
            photos TEXT,
            pdf_path TEXT,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE package_inquiries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            package_type TEXT,
            package_name TEXT,
            client_name TEXT,
            destination TEXT,
            city_name TEXT,
            hotel_name TEXT,
            check_in_date TEXT,
            check_out_date TEXT,
            no_of_guests TEXT,
            meal_plan TEXT,
            accommodation TEXT,
            transportation TEXT,
            inclusion TEXT,
            exclusion TEXT,
            day_wise_itinerary TEXT,
            terms_conditions TEXT,
            photos TEXT,
            pdf_path TEXT,
            created_at TEXT NOT NULL
          )
        ''');
        await _createChecklistTable(db);
        await _createTripTable(db);
        await _createChecklistProfileTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createChecklistTable(db);
        }
        if (oldVersion < 3) {
          await _createTripTable(db);
        }
        if (oldVersion < 4) {
          await _ensureChecklistDestinationColumn(db);
        }
        if (oldVersion < 5) {
          await _ensureSmartChecklistColumns(db);
          await _ensureTripProfileColumns(db);
        }
        if (oldVersion < 6) {
          await _createChecklistProfileTable(db);
          // Existing users already have a checklist for their saved trip.
          await db.execute('''
            INSERT OR IGNORE INTO checklist_profile
              (destination, gender, age, updated_at)
            SELECT TRIM(destination), gender, age, updated_at FROM trip_plan
          ''');
        }
      },
    );
  }

  static Future<void> _createChecklistTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS travel_checklist (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        destination TEXT NOT NULL DEFAULT 'General',
        reason TEXT,
        completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _ensureChecklistDestinationColumn(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(travel_checklist)');
    final hasDestination =
        columns.any((column) => column['name'] == 'destination');
    if (!hasDestination) {
      await db.execute(
        "ALTER TABLE travel_checklist ADD COLUMN destination TEXT NOT NULL DEFAULT 'General'",
      );
    }
  }

  static Future<void> _ensureSmartChecklistColumns(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(travel_checklist)');
    final names = columns.map((column) => column['name']).toSet();
    if (!names.contains('reason')) {
      await db.execute(
        'ALTER TABLE travel_checklist ADD COLUMN reason TEXT',
      );
    }
  }

  static Future<void> _createTripTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS trip_plan (
        id INTEGER PRIMARY KEY,
        trip_name TEXT NOT NULL,
        destination TEXT NOT NULL,
        travel_date TEXT NOT NULL,
        notes TEXT,
        gender TEXT NOT NULL DEFAULT 'Prefer not to say',
        age INTEGER NOT NULL DEFAULT 18,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  /// Age and gender used to build the checklist of each destination.
  static Future<void> _createChecklistProfileTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS checklist_profile (
        destination TEXT PRIMARY KEY,
        gender TEXT NOT NULL,
        age INTEGER NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _ensureTripProfileColumns(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(trip_plan)');
    final names = columns.map((column) => column['name']).toSet();
    if (!names.contains('gender')) {
      await db.execute(
        "ALTER TABLE trip_plan ADD COLUMN gender TEXT NOT NULL DEFAULT 'Prefer not to say'",
      );
    }
    if (!names.contains('age')) {
      await db.execute(
        'ALTER TABLE trip_plan ADD COLUMN age INTEGER NOT NULL DEFAULT 18',
      );
    }
  }

  Future<int> insertUser({
    required String email,
    required String passwordHash,
  }) async {
    final db = await database;
    return db.insert(
      'users',
      {
        'email': email,
        'password_hash': passwordHash,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<void> ensureUser({
    required String email,
    required String passwordHash,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (await getUserByEmail(normalizedEmail) == null) {
      await insertUser(
        email: normalizedEmail,
        passwordHash: passwordHash,
      );
    }
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> updateUserPassword({
    required String email,
    required String passwordHash,
  }) async {
    final db = await database;
    await db.update(
      'users',
      {'password_hash': passwordHash},
      where: 'email = ?',
      whereArgs: [email],
    );
  }

  Future<int> insertHotelInquiry(Map<String, dynamic> data) async {
    final db = await database;
    final row = Map<String, dynamic>.from(data);
    row['photos'] = jsonEncode(row['photos'] ?? []);
    row['created_at'] = DateTime.now().toIso8601String();
    return db.insert('hotel_inquiries', row);
  }

  Future<void> deleteHotelInquiry(int id) async {
    final db = await database;
    await db.delete('hotel_inquiries', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertPackageInquiry(Map<String, dynamic> data) async {
    final db = await database;
    final row = Map<String, dynamic>.from(data);
    row['photos'] = jsonEncode(row['photos'] ?? []);
    row['created_at'] = DateTime.now().toIso8601String();
    return db.insert('package_inquiries', row);
  }

  Future<void> deletePackageInquiry(int id) async {
    final db = await database;
    await db.delete('package_inquiries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getInquiryHistory() async {
    final db = await database;
    final hotelRows = await db.query(
      'hotel_inquiries',
      orderBy: 'created_at DESC',
    );
    final packageRows = await db.query(
      'package_inquiries',
      orderBy: 'created_at DESC',
    );

    final history = <Map<String, dynamic>>[];
    for (final row in hotelRows) {
      history.add({
        ...row,
        'type': 'hotel',
        'title': row['hotel_name']?.toString().isNotEmpty == true
            ? row['hotel_name']
            : 'Hotel inquiry',
        'subtitle': row['destination'],
        'photos': _decodePhotos(row['photos']),
      });
    }

    for (final row in packageRows) {
      history.add({
        ...row,
        'type': 'package',
        'title': row['package_name']?.toString().isNotEmpty == true
            ? row['package_name']
            : 'Package inquiry',
        'subtitle': row['destination'],
        'photos': _decodePhotos(row['photos']),
      });
    }

    history.sort(
      (a, b) =>
          (b['created_at'] as String).compareTo(a['created_at'] as String),
    );
    return history;
  }

  Future<List<Map<String, dynamic>>> getChecklist() async {
    final db = await database;
    return db.query(
      'travel_checklist',
      orderBy: 'completed ASC, created_at ASC',
    );
  }

  /// Newest first.
  Future<List<Map<String, dynamic>>> getChecklistProfiles() async {
    final db = await database;
    return db.query('checklist_profile', orderBy: 'updated_at DESC');
  }

  Future<int> addChecklistItem(
    String title, {
    String destination = 'General',
  }) async {
    final db = await database;
    return db.insert(
      'travel_checklist',
      {
        'title': title.trim(),
        'destination':
            destination.trim().isEmpty ? 'General' : destination.trim(),
        'completed': 0,
        'created_at': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<void> toggleChecklistItem(int id, bool completed) async {
    final db = await database;
    await db.update(
      'travel_checklist',
      {'completed': completed ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteChecklistItem(int id) async {
    final db = await database;
    await db.delete(
      'travel_checklist',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearCompletedChecklist({String? destination}) async {
    final db = await database;
    if (destination == null || destination == 'All') {
      await db.delete(
        'travel_checklist',
        where: 'completed = ?',
        whereArgs: [1],
      );
    } else {
      await db.delete(
        'travel_checklist',
        where: 'completed = ? AND destination = ?',
        whereArgs: [1, destination],
      );
    }
  }

  Future<Map<String, dynamic>?> getTripPlan() async {
    final db = await database;
    final rows = await db.query(
      'trip_plan',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> saveTripPlan({
    required String tripName,
    required String destination,
    required String travelDate,
    required String notes,
    required String gender,
    required int age,
  }) async {
    final db = await database;
    await db.insert(
      'trip_plan',
      {
        'id': 1,
        'trip_name': tripName.trim(),
        'destination': destination.trim(),
        'travel_date': travelDate,
        'notes': notes.trim(),
        'gender': gender,
        'age': age,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await seedTravelChecklist(
      destination: destination,
      gender: gender,
      age: age,
    );
  }

  Future<void> clearTripPlan() async {
    final db = await database;
    await db.delete('trip_plan', where: 'id = ?', whereArgs: [1]);
  }

  Future<void> seedTravelChecklist({
    String destination = 'General',
    String gender = 'Prefer not to say',
    int age = 18,
  }) async {
    final db = await database;
    final normalizedDestination =
        destination.trim().isEmpty ? 'General' : destination.trim();
    final recommendations = SmartChecklistEngine.recommend(
      destination: normalizedDestination,
      gender: gender,
      age: age,
    );
    final existing = await db.query(
      'travel_checklist',
      columns: ['title', 'destination'],
    );
    final existingTitles = existing
        .map(
          (item) =>
              '${item['destination'].toString().toLowerCase()}|${item['title'].toString().toLowerCase()}',
        )
        .toSet();
    final now = DateTime.now();
    await db.insert(
      'checklist_profile',
      {
        'destination': normalizedDestination,
        'gender': gender,
        'age': age,
        'updated_at': now.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    for (var index = 0; index < recommendations.length; index++) {
      final item = recommendations[index];
      final title = item.title;
      final key =
          '${normalizedDestination.toLowerCase()}|${title.toLowerCase()}';
      if (!existingTitles.contains(key)) {
        await db.insert(
          'travel_checklist',
          {
            'title': title,
            'destination': normalizedDestination,
            'reason': item.reason,
            'completed': 0,
            'created_at':
                now.add(Duration(milliseconds: index)).toIso8601String(),
          },
        );
      }
    }
  }

  List<String> _decodePhotos(dynamic value) {
    if (value is! String || value.isEmpty) {
      return [];
    }
    try {
      return List<String>.from(jsonDecode(value) as List);
    } catch (_) {
      return [];
    }
  }
}
