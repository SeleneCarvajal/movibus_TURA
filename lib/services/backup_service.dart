import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/destino.dart';

class BackupService {

  /// EXPORTAR DESTINOS A JSON
  static Future<String> exportDestinosToJson(List<Destino> destinos) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/destinos_backup.json');

    final jsonData = destinos.map((d) => d.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonData));

    return file.path;
  }

  /// IMPORTAR DESTINOS DESDE JSON
  static Future<List<Destino>> importDestinosFromJson() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/destinos_backup.json');

    if (!await file.exists()) {
      throw Exception("No existe respaldo");
    }

    final contenido = await file.readAsString();
    final List data = jsonDecode(contenido);

    return data.map((e) => Destino.fromJson(e)).toList();
  }
}

