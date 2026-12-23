import 'dart:convert';

import 'package:path/path.dart';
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
      version: 1,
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
      },
    );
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
