import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;     
  static const bool modeRentanSqlInjection = false;

  Future get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'user_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT,
            password TEXT
          )
        ''');
      },
    );
  }

  Future registerUser(String username, String password) async {
    final Database db = await database;
    return await db.insert('users', {
      'username': username,
      'password': password,
    });
  }

  Future loginUser(String username, String password) async {
    final Database db = await database;

    if (modeRentanSqlInjection) {
      // SKENARIO 1A RENTAN SQL INJECTION 
      final result = await db.rawQuery(
        "SELECT * FROM users WHERE username = '$username' AND password = '$password'",
      );
      return result.isNotEmpty ? result.first : null;
    } else {
      // SKENARIO 1B AMAN DENGAN WHEREARGS 
      final result = await db.query(
        'users',
        where: 'username = ? AND password = ?',
        whereArgs: [username, password],
      );
      return result.isNotEmpty ? result.first : null;
    }
  }
}