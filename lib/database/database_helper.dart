import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  // 데이터베이스 초기화 (웹/모바일 플랫폼 지원)
  static Future<void> initialize() async {
    if (kIsWeb) {
      // 웹 플랫폼용 SQLite 초기화
      databaseFactory = databaseFactoryFfiWeb;
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;
    if (kIsWeb) {
      path = 'devhub.db';
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, 'devhub.db');
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 히스토리 테이블 (도구 사용 기록)
    await db.execute('''
      CREATE TABLE history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tool_type TEXT NOT NULL,
        tool_name TEXT NOT NULL,
        input_data TEXT,
        output_data TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // 즐겨찾기 테이블
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tool_type TEXT NOT NULL,
        tool_name TEXT NOT NULL,
        data TEXT,
        title TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // 설정 테이블
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // 데이터베이스 버전 업그레이드 시 마이그레이션 처리
  }

  // === 히스토리 CRUD ===

  // 히스토리 추가
  Future<int> insertHistory({
    required String toolType,
    required String toolName,
    String? inputData,
    String? outputData,
  }) async {
    final db = await database;
    return await db.insert('history', {
      'tool_type': toolType,
      'tool_name': toolName,
      'input_data': inputData,
      'output_data': outputData,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // 히스토리 조회
  Future<List<Map<String, dynamic>>> getHistory({
    String? toolType,
    int limit = 50,
  }) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (toolType != null) {
      whereClause = 'WHERE tool_type = ?';
      whereArgs = [toolType];
    }

    return await db.rawQuery('''
      SELECT * FROM history $whereClause
      ORDER BY created_at DESC
      LIMIT ?
    ''', [...whereArgs, limit]);
  }

  // 히스토리 삭제
  Future<int> deleteHistory(int id) async {
    final db = await database;
    return await db.delete('history', where: 'id = ?', whereArgs: [id]);
  }

  // 히스토리 전체 삭제
  Future<int> clearHistory({String? toolType}) async {
    final db = await database;
    if (toolType != null) {
      return await db.delete('history', where: 'tool_type = ?', whereArgs: [toolType]);
    }
    return await db.delete('history');
  }

  // === 즐겨찾기 CRUD ===

  // 즐겨찾기 추가
  Future<int> insertFavorite({
    required String toolType,
    required String toolName,
    String? data,
    String? title,
  }) async {
    final db = await database;
    return await db.insert('favorites', {
      'tool_type': toolType,
      'tool_name': toolName,
      'data': data,
      'title': title,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // 즐겨찾기 조회
  Future<List<Map<String, dynamic>>> getFavorites({String? toolType}) async {
    final db = await database;
    if (toolType != null) {
      return await db.query(
        'favorites',
        where: 'tool_type = ?',
        whereArgs: [toolType],
        orderBy: 'created_at DESC',
      );
    }
    return await db.query('favorites', orderBy: 'created_at DESC');
  }

  // 즐겨찾기 삭제
  Future<int> deleteFavorite(int id) async {
    final db = await database;
    return await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  // === 설정 CRUD ===

  // 설정 저장
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 설정 조회
  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (result.isEmpty) return null;
    return result.first['value'] as String;
  }

  // 설정 삭제
  Future<int> deleteSetting(String key) async {
    final db = await database;
    return await db.delete('settings', where: 'key = ?', whereArgs: [key]);
  }

  // 데이터베이스 닫기
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
