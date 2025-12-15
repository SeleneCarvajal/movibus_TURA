import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/profile_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB("perfiles.db");
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE perfiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        edad TEXT NOT NULL,
        telefono TEXT NOT NULL,
        correo TEXT NOT NULL,
        ciudad TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertProfile(ProfileModel perfil) async {
    final db = await instance.database;
    return await db.insert("perfiles", perfil.toMap());
  }

  Future<List<ProfileModel>> getProfiles() async {
    final db = await instance.database;
    final result = await db.query("perfiles");
    return result.map((e) => ProfileModel.fromMap(e)).toList();
  }

  Future<int> updateProfile(ProfileModel perfil) async {
    final db = await instance.database;
    return await db.update(
      "perfiles",
      perfil.toMap(),
      where: "id = ?",
      whereArgs: [perfil.id],
    );
  }

  Future<int> deleteProfile(int id) async {
    final db = await instance.database;
    return await db.delete(
      "perfiles",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}
