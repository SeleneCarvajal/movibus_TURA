import 'package:firebase_database/firebase_database.dart';
import 'local_database.dart';

class RemoteSync {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('destinos');

  /// Sincroniza destinos locales pendientes hacia Firebase
  Future<void> syncLocalToRemote() async {
    try {
      var pendientes = await LocalDatabase.getPendientes();
      for (var destino in pendientes) {
        await _dbRef.push().set({'nombre': destino['nombre']});
        await LocalDatabase.marcarSincronizado(destino['id']);
      }
    } catch (e) {
      //print("Error al sincronizar con remoto: $e");
    }
  }

  /// Descarga destinos desde Firebase y los guarda en local
  Future<void> syncRemoteToLocal() async {
    try {
      final snapshot = await _dbRef.get();
      if (snapshot.exists && snapshot.value is Map) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        final destinosLocales = await LocalDatabase.getDestinos();

        for (var entry in data.entries) {
          final destino = Map<String, dynamic>.from(entry.value as Map);
          final nombre = destino['nombre'] as String;
          final existe = destinosLocales.any((d) => d['nombre'] == nombre);
          if (!existe) {
            await LocalDatabase.insertDestino(nombre);
          }
        }
      }
    } catch (e) {
      //print("Error al traer datos remotos: $e");
    }
  }
  /// Eliminar destino en Firebase y en local
  Future<void> eliminarDestinoRemoto(String nombre) async {
    try {
      final snapshot = await _dbRef.get();
      if (snapshot.exists && snapshot.value is Map) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        for (var entry in data.entries) {
          final destino = Map<String, dynamic>.from(entry.value as Map);
          if (destino['nombre'] == nombre) {
            await _dbRef.child(entry.key).remove();
          }
        }
      }
      // También eliminar en local
      final destinosLocales = await LocalDatabase.getDestinos();
      for (var destino in destinosLocales) {
        if (destino['nombre'] == nombre) {
          await LocalDatabase.eliminarDestino(destino['id']);
        }
      }
    } catch (e) {
      //print("Error al eliminar destino remoto: $e");
    }
  }
}
