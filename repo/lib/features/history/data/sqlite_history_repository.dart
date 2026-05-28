import 'dart:convert';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../../core/models/prediction.dart';
import '../../../core/repositories/history_repository.dart';

class SqliteHistoryRepository implements HistoryRepository {
  static Database? _database;
  static const String _tableName = 'predictions';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'history.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        imagePath TEXT NOT NULL,
        top3 TEXT NOT NULL,
        unsure INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<void> add(PredictionResult item) async {
    final db = await database;
    await db.insert(
      _tableName,
      {
        'imagePath': item.imagePath,
        'top3': jsonEncode(item.top3.map((e) => e.toJson()).toList()),
        'unsure': item.unsure ? 1 : 0,
        'createdAt': item.createdAt.toIso8601String(),
      },
    );
  }

  @override
  Future<List<PredictionResult>> all() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'createdAt DESC',
    );

    return maps.map((map) {
      final top3Json = jsonDecode(map['top3'] as String) as List<dynamic>;
      final top3 = top3Json
          .map((e) => Prediction.fromJson(e as Map<String, dynamic>))
          .toList();
      
      return PredictionResult(
        imagePath: map['imagePath'] as String,
        top3: top3,
        unsure: (map['unsure'] as int) == 1,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
    }).toList();
  }

  @override
  Future<void> clear() async {
    final db = await database;
    await db.delete(_tableName);
  }
}