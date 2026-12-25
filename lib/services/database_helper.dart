import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/property.dart';
import '../models/user.dart';
import '../models/booking.dart';
import '../models/message.dart';
import 'mock_data_provider.dart';

/// Central SQLite persistence layer for the IJAR+ application.
/// Manages schema creation, migration up to v3 (condition, furnished,
/// verified accounts, and 19 Bechar seed listings), and full CRUD operations.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  Database? _database;

  static const int _dbVersion = 5;
  static const String _dbName = 'ijar_plus_bechar.db';

  DatabaseHelper._init();

  /// Returns an active SQLite database instance, or null on Web builds.
  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    try {
      _database = await _initDB(_dbName);
      return _database!;
    } catch (e) {
      debugPrint('SQLite initialization skipped or failed: $e');
      return null;
    }
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Creates all core tables and seeds initial Bechar listings and role accounts.
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE properties (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        wilaya TEXT NOT NULL DEFAULT 'بشار',
        daira TEXT NOT NULL,
        neighborhood TEXT NOT NULL,
        locationUrl TEXT,
        price REAL NOT NULL,
        area REAL DEFAULT 0,
        bedrooms INTEGER DEFAULT 1,
        bathrooms INTEGER DEFAULT 1,
        type TEXT NOT NULL,
        condition TEXT DEFAULT 'جيدة',
        furnished TEXT DEFAULT 'لا',
        description TEXT,
        phone TEXT,
        images TEXT,
        createdAt TEXT,
        ownerId TEXT,
        isFavorite INTEGER DEFAULT 0,
        isPromoted INTEGER DEFAULT 0,
        promotedUntil TEXT,
        viewsCount INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT,
        avatarUrl TEXT,
        is_verified INTEGER DEFAULT 0,
        createdAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        property_id TEXT NOT NULL,
        property_title TEXT,
        tenant_id INTEGER NOT NULL,
        tenant_name TEXT,
        owner_id TEXT,
        start_date TEXT NOT NULL,
        months INTEGER DEFAULT 1,
        total_price REAL DEFAULT 0,
        notes TEXT,
        status TEXT DEFAULT 'pending',
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        property_id TEXT,
        property_title TEXT,
        sender_id INTEGER NOT NULL,
        sender_name TEXT NOT NULL,
        receiver_id INTEGER NOT NULL,
        receiver_name TEXT NOT NULL,
        content TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER DEFAULT 0
      )
    ''');

    await _seedInitialData(db);
  }

  /// Upgrades older schema versions to v3 cleanly while preserving user accounts.
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS messages');
      await db.execute('DROP TABLE IF EXISTS bookings');
      await db.execute('DROP TABLE IF EXISTS properties');
      await db.execute('DROP TABLE IF EXISTS users');
      await _createDB(db, newVersion);
      return;
    }

    if (oldVersion < 3) {
      try {
        await db.execute("ALTER TABLE properties ADD COLUMN condition TEXT DEFAULT 'جيدة'");
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE properties ADD COLUMN furnished TEXT DEFAULT 'لا'");
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE users ADD COLUMN is_verified INTEGER DEFAULT 0");
      } catch (_) {}
      await _seedInitialData(db);
    }

    if (oldVersion < 4) {
      await db.update(
        'properties',
        {'price': 30000.0},
        where: 'id = ?',
        whereArgs: ['ok_d58691523'],
      );
    }

    if (oldVersion < 5) {
      for (final prop in MockDataProvider.getInitialProperties()) {
        if (prop.images.isNotEmpty) {
          await db.update(
            'properties',
            {'images': prop.toMap()['images']},
            where: 'id = ?',
            whereArgs: [prop.id],
          );
        }
      }
    }
  }

  /// Seeds verified Bechar properties and initial user accounts.
  Future<void> _seedInitialData(Database db) async {
    for (final user in MockDataProvider.getInitialUsers()) {
      await db.insert(
        'users',
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    for (final prop in MockDataProvider.getInitialProperties()) {
      await db.insert(
        'properties',
        prop.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // -------------------- Property CRUD --------------------

  Future<int> insertProperty(Property property) async {
    final db = await database;
    if (db == null) return 1;
    return await db.insert(
      'properties',
      property.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Fetches all Bechar properties, ordering promoted listings first, then newest.
  Future<List<Property>> getProperties() async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query(
      'properties',
      orderBy: 'isPromoted DESC, createdAt DESC',
    );
    return maps.map((map) => Property.fromMap(map)).toList();
  }

  Future<Property?> getPropertyById(String id) async {
    final db = await database;
    if (db == null) return null;
    final maps = await db.query(
      'properties',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Property.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateProperty(Property property) async {
    final db = await database;
    if (db == null) return 1;
    return await db.update(
      'properties',
      property.toMap(),
      where: 'id = ?',
      whereArgs: [property.id],
    );
  }

  Future<int> deleteProperty(String id) async {
    final db = await database;
    if (db == null) return 1;
    return await db.delete(
      'properties',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // -------------------- User CRUD --------------------

  Future<int> insertUser(User user) async {
    final db = await database;
    if (db == null) return user.id > 0 ? user.id : DateTime.now().millisecondsSinceEpoch % 100000;
    final map = user.toMap()..remove('id');
    return await db.insert(
      'users',
      map,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    if (db == null) return null;
    final maps = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase().trim()],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    if (db == null) return null;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    if (db == null) return MockDataProvider.getInitialUsers();
    final maps = await db.query('users', orderBy: 'id ASC');
    return maps.map((map) => User.fromMap(map)).toList();
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    if (db == null) return 1;
    return await db.update(
      'users',
      user.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> setUserVerified(int userId, bool isVerified) async {
    final db = await database;
    if (db == null) return 1;
    return await db.update(
      'users',
      {'is_verified': isVerified ? 1 : 0},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    if (db == null) return 1;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // -------------------- Booking CRUD --------------------

  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    if (db == null) return 1;
    final map = booking.toMap()..remove('id');
    return await db.insert('bookings', map);
  }

  Future<List<Booking>> getBookings() async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query('bookings', orderBy: 'created_at DESC');
    return maps.map((m) => Booking.fromMap(m)).toList();
  }

  Future<int> updateBookingStatus(int bookingId, String status) async {
    final db = await database;
    if (db == null) return 1;
    return await db.update(
      'bookings',
      {'status': status},
      where: 'id = ?',
      whereArgs: [bookingId],
    );
  }

  // -------------------- Messages CRUD --------------------

  Future<int> insertMessage(ChatMessage message) async {
    final db = await database;
    if (db == null) return 1;
    final map = message.toMap()..remove('id');
    return await db.insert('messages', map);
  }

  Future<List<ChatMessage>> getMessagesForUser(int userId) async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query(
      'messages',
      where: 'sender_id = ? OR receiver_id = ?',
      whereArgs: [userId, userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => ChatMessage.fromMap(m)).toList();
  }

  Future<List<ChatMessage>> getAllMessages() async {
    final db = await database;
    if (db == null) return [];
    final maps = await db.query('messages', orderBy: 'created_at DESC');
    return maps.map((m) => ChatMessage.fromMap(m)).toList();
  }

  Future<void> markMessagesAsRead(int receiverId) async {
    final db = await database;
    if (db == null) return;
    await db.update(
      'messages',
      {'is_read': 1},
      where: 'receiver_id = ?',
      whereArgs: [receiverId],
    );
  }

  Future<void> close() async {
    final db = await database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
