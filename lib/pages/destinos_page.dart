import 'package:flutter/material.dart';
import '../services/local_database.dart';
import '../services/remote_sync.dart';
import '../services/connectivity_service.dart';
import '../models/destino.dart';
import '../services/backup_service.dart';

class DestinosPage extends StatefulWidget {
  const DestinosPage({super.key});

  @override
  State<DestinosPage> createState() => _DestinosPageState();
}

class _DestinosPageState extends State<DestinosPage> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _destinos = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDestinos();
    _escucharConexion();
  }

  /// Cargar destinos desde local (y remoto si hay conexión)
  Future<void> _cargarDestinos() async {
    setState(() => _cargando = true);

    if (await ConnectivityService.hayConexion()) {
      await RemoteSync().syncRemoteToLocal();
      await RemoteSync().syncLocalToRemote();
    }

    var lista = await LocalDatabase.getDestinos();
    setState(() {
      _destinos = lista;
      _cargando = false;
    });
  }

  /// Escuchar cambios de conexión en tiempo real
  void _escucharConexion() {
    ConnectivityService.conexionStream.listen((online) {
      if (online) {
        _sincronizarPendientes();
      }
    });
  }

  Future<void> _sincronizarPendientes() async {
    await RemoteSync().syncLocalToRemote();
    await _cargarDestinos();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Se agregó registro pendiente"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// Agregar destino
  void _agregarDestino() async {
    if (_controller.text.isEmpty) return;

    String nombreDestino = _controller.text;

    await LocalDatabase.insertDestino(nombreDestino);

    List<Map<String, dynamic>> listaActualizada =
        await LocalDatabase.getDestinos();

    setState(() {
      _destinos = List.from(listaActualizada);
    });

    _controller.clear();

    if (await ConnectivityService.hayConexion()) {
      await RemoteSync().syncLocalToRemote();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Destino agregado y sincronizado correctamente"),
          duration: Duration(seconds: 2),
        ),
      );
    }
    if (!mounted) {
      return;
    }
    else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Destino agregado localmente (sin conexión)"),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  /// Eliminar destino
  void _eliminarDestino(int index) async {
    int id = _destinos[index]['id'];
    String nombre = _destinos[index]['nombre'];

    await LocalDatabase.eliminarDestino(id);

    if (await ConnectivityService.hayConexion()) {
      await RemoteSync().eliminarDestinoRemoto(nombre);
    }

    await _cargarDestinos();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Destino eliminado")));
  }

  // ==========================================================
  // FUNCIÓN DE RESPALDO / EXPORTACIÓN A JSON
  // ==========================================================
  Future<void> _respaldarDestinos() async {
    List<Destino> lista = _destinos.map((d) {
      return Destino(id: d['id'], nombre: d['nombre']);
    }).toList();

    final path = await BackupService.exportDestinosToJson(lista);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Respaldo creado correctamente\n$path'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ==========================================================
  // FUNCIÓN DE RESTAURACIÓN / IMPORTACIÓN DESDE JSON
  // ==========================================================
  Future<void> _restaurarDestinos() async {
    try {
      List<Destino> lista = await BackupService.importDestinosFromJson();

      // Insertar destinos restaurados en la BD local
      for (var d in lista) {
        await LocalDatabase.insertDestino(d.nombre);
      }

      await _cargarDestinos();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Destinos restaurados correctamente"),
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No se encontró un respaldo para restaurar"),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Selecciona tu destino"),
        backgroundColor: const Color(0xFF229C61),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 10),

                /// CAMPO PARA AGREGAR DESTINO
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            labelText: "Escribe un nuevo destino",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _agregarDestino,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6A341F),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                        child: const Text(
                          "Agregar",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                const Text(
                  "Lista de destinos:",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                /// LISTA DE DESTINOS
                Expanded(
                  child: ListView.builder(
                    itemCount: _destinos.length,
                    itemBuilder: (context, index) {
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        elevation: 4,
                        child: ListTile(
                          leading: const Icon(
                            Icons.location_city,
                            color: Colors.green,
                          ),
                          title: Text(
                            _destinos[index]['nombre'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _eliminarDestino(index),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                /// BOTÓN DE RESPALDO
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ElevatedButton.icon(
                    onPressed: _respaldarDestinos,
                    icon: const Icon(Icons.save_alt),
                    label: const Text(
                      "Respaldar destinos (JSON)",
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellowAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                /// BOTÓN DE RESTAURACIÓN
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ElevatedButton.icon(
                    onPressed: _restaurarDestinos,
                    icon: const Icon(Icons.restore),
                    label: const Text(
                      "Restaurar destinos (JSON)",
                      style: TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                /// BOTÓN REGRESAR
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6A341F),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      "Regresar",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
