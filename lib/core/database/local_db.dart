import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_profile.dart';

class LocalDbService {
  static const _dbName = 'rongchokh_offline.db';
  static const _tableUsers = 'users';
  static const _prefUsersKey = 'rongchokh_users_store';
  static const _prefSessionKey = 'rongchokh_active_user_id';

  Database? _db;

  bool get _useSqflite =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<Database?> _getDatabase() async {
    if (!_useSqflite) return null;
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableUsers (
            user_id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL,
            password_hash TEXT NOT NULL,
            is_new_user INTEGER NOT NULL,
            vision_profile_json TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  /// Simple deterministic offline password hash (replace with Firebase Auth in production)
  static String hashPassword(String raw) {
    int hash = 5381;
    for (int i = 0; i < raw.length; i++) {
      hash = ((hash << 5) + hash) ^ raw.codeUnitAt(i);
      hash &= 0x7fffffff;
    }
    return 'rk_${hash.toRadixString(16)}_${raw.length}';
  }

  Future<UserProfile?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await findByEmail(normalizedEmail);
    if (existing != null) return null;

    final user = UserProfile(
      userId: 'usr_${DateTime.now().millisecondsSinceEpoch % 1000000}',
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: hashPassword(password),
      isNewUser: true,
      visionProfile: VisionProfile.defaultNormal(),
    );

    await saveUser(user);
    await setActiveSession(user.userId);
    return user;
  }

  Future<UserProfile?> loginUser({
    required String email,
    required String password,
  }) async {
    final user = await findByEmail(email.trim().toLowerCase());
    if (user == null) return null;
    if (user.passwordHash != hashPassword(password)) return null;
    await setActiveSession(user.userId);
    return user;
  }

  Future<void> saveUser(UserProfile user) async {
    final db = await _getDatabase();
    if (db != null) {
      await db.insert(
        _tableUsers,
        {
          'user_id': user.userId,
          'name': user.name,
          'email': user.email,
          'password_hash': user.passwordHash,
          'is_new_user': user.isNewUser ? 1 : 0,
          'vision_profile_json': jsonEncode(user.visionProfile.toJson()),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final map = _readPrefsUsers(prefs);
    map[user.userId] = user.toJson();
    await prefs.setString(_prefUsersKey, jsonEncode(map));
  }

  Future<UserProfile?> findByEmail(String email) async {
    final db = await _getDatabase();
    if (db != null) {
      final rows = await db.query(
        _tableUsers,
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return _fromSqliteRow(rows.first);
    }

    final prefs = await SharedPreferences.getInstance();
    final map = _readPrefsUsers(prefs);
    for (final entry in map.values) {
      final u = UserProfile.fromJson(entry as Map<String, dynamic>);
      if (u.email == email) return u;
    }
    return null;
  }

  Future<UserProfile?> findById(String userId) async {
    final db = await _getDatabase();
    if (db != null) {
      final rows = await db.query(
        _tableUsers,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return _fromSqliteRow(rows.first);
    }

    final prefs = await SharedPreferences.getInstance();
    final map = _readPrefsUsers(prefs);
    final raw = map[userId];
    if (raw == null) return null;
    return UserProfile.fromJson(raw as Map<String, dynamic>);
  }

  Future<void> setActiveSession(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (userId == null) {
      await prefs.remove(_prefSessionKey);
    } else {
      await prefs.setString(_prefSessionKey, userId);
    }
  }

  Future<UserProfile?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString(_prefSessionKey);
    if (uid == null) return null;
    return findById(uid);
  }

  UserProfile _fromSqliteRow(Map<String, Object?> row) {
    return UserProfile(
      userId: row['user_id'] as String,
      name: row['name'] as String,
      email: row['email'] as String,
      passwordHash: row['password_hash'] as String,
      isNewUser: (row['is_new_user'] as int) == 1,
      visionProfile: VisionProfile.fromJson(
        jsonDecode(row['vision_profile_json'] as String)
            as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> _readPrefsUsers(SharedPreferences prefs) {
    final str = prefs.getString(_prefUsersKey);
    if (str == null || str.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(str) as Map);
  }
}
