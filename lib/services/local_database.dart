import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static Database? _db;

  static Future<Database> getDatabase() async {
    if (_db != null) return _db!;
    _db = await openDatabase(
      join(await getDatabasesPath(), 'movi_bus.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE destinos(id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT, sincronizado INTEGER)',
        );
      },
      version: 1,
    );
    return _db!;
  }

  /// Insertar destino en local (sincronizado = 0 por defecto)
  static Future<int> insertDestino(String nombre) async {
    final db = await getDatabase();
    return await db.insert('destinos', {'nombre': nombre, 'sincronizado': 0});
  }

  /// Obtener todos los destinos
  static Future<List<Map<String, dynamic>>> getDestinos() async {
    final db = await getDatabase();
    return db.query('destinos');
  }

  /// Obtener solo los destinos pendientes de sincronizar
  static Future<List<Map<String, dynamic>>> getPendientes() async {
    final db = await getDatabase();
    return db.query('destinos', where: 'sincronizado = ?', whereArgs: [0]);
  }

  /// Eliminar destino por ID
  static Future<void> eliminarDestino(int id) async {
    final db = await getDatabase();
    await db.delete('destinos', where: 'id = ?', whereArgs: [id]);
  }

  /// Marcar destino como sincronizado
  static Future<void> marcarSincronizado(int id) async {
    final db = await getDatabase();
    await db.update(
      'destinos',
      {'sincronizado': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
