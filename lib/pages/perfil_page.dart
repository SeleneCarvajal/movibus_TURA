import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/profile_model.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final _formKey = GlobalKey<FormState>();

  // Controladores para formulario
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _edadController = TextEditingController();
  final TextEditingController _telController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _ciudadController = TextEditingController();

  // Controlador del campo de búsqueda
  final TextEditingController _buscarController = TextEditingController();

  // Lista original desde la BD
  List<ProfileModel> _perfiles = [];

  // Lista filtrada según lo que escriba el usuario
  List<ProfileModel> _perfilesFiltrados = [];

  @override
  void initState() {
    super.initState();
    _cargarPerfiles(); // Carga inicial desde SQLite

    // Cuando cambie el texto en el buscador, filtrar automáticamente
    _buscarController.addListener(() {
      _filtrarPerfiles(_buscarController.text);
    });
  }

  // ================== CARGAR PERFILES =====================

  Future<void> _cargarPerfiles() async {
    final data = await DatabaseHelper.instance.getProfiles();
    setState(() {
      _perfiles = data;

      // Aplicar filtro (si el campo de búsqueda tiene texto)
      _filtrarPerfiles(_buscarController.text);
    });
  }

  // ============= FILTRAR PERFILES (BÚSQUEDA) ===============

  void _filtrarPerfiles(String texto) {
    // Convierte a minúsculas para hacer la búsqueda más flexible
    final query = texto.toLowerCase();

    setState(() {
      _perfilesFiltrados = _perfiles.where((perfil) {
        return perfil.nombre.toLowerCase().contains(query) ||
            perfil.correo.toLowerCase().contains(query) ||
            perfil.telefono.toLowerCase().contains(query) ||
            perfil.ciudad.toLowerCase().contains(query);
      }).toList();
    });
  }

  // =============== REGISTRAR PERFIL ======================

  void _registrarPerfil() async {
    if (_formKey.currentState!.validate()) {
      final nuevo = ProfileModel(
        nombre: _nombreController.text,
        edad: _edadController.text,
        telefono: _telController.text,
        correo: _correoController.text,
        ciudad: _ciudadController.text,
      );

      await DatabaseHelper.instance.insertProfile(nuevo);
      await _cargarPerfiles();

      if(!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Perfil registrado correctamente")),
      );

      _limpiarCampos();
    }
  }

  // ================= LIMPIAR CAMPOS =======================

  void _limpiarCampos() {
    _nombreController.clear();
    _edadController.clear();
    _telController.clear();
    _correoController.clear();
    _ciudadController.clear();
  }

  // ================== EDITAR PERFIL =======================

  void _editarPerfil(ProfileModel perfil) {
    // Cargar datos del perfil en los controladores
    _nombreController.text = perfil.nombre;
    _edadController.text = perfil.edad;
    _telController.text = perfil.telefono;
    _correoController.text = perfil.correo;
    _ciudadController.text = perfil.ciudad;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Editar perfil"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _campo("Nombre completo", _nombreController, validarNombre, Colors.orange.shade100),
                _campo("Edad", _edadController, validarEdad, Colors.blue.shade100),
                _campo("Teléfono", _telController, validarTelefono, Colors.green.shade100),
                _campo("Correo electrónico", _correoController, validarCorreo, Colors.pink.shade100),
                _campo("Ciudad", _ciudadController, validarCiudad, Colors.yellow.shade100),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final actualizado = ProfileModel(
                    id: perfil.id,
                    nombre: _nombreController.text,
                    edad: _edadController.text,
                    telefono: _telController.text,
                    correo: _correoController.text,
                    ciudad: _ciudadController.text,
                  );

                  await DatabaseHelper.instance.updateProfile(actualizado);
                  await _cargarPerfiles();

                  if(!mounted) return;

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Perfil editado correctamente")),
                  );
                }
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  // ================== UI PRINCIPAL ========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registro de perfil"),
        backgroundColor: Colors.blueGrey,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [

            // ========== CAMPO DE BÚSQUEDA =====================

            TextField(
              controller: _buscarController,
              decoration: InputDecoration(
                labelText: "Buscar",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade200,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),

            const SizedBox(height: 10),

            // ================== FORMULARIO ====================

            Form(
              key: _formKey,
              child: Column(
                children: [
                  _campo("Nombre completo", _nombreController, validarNombre, Colors.orange.shade100),
                  _campo("Edad", _edadController, validarEdad, Colors.blue.shade100),
                  _campo("Teléfono", _telController, validarTelefono, Colors.green.shade100),
                  _campo("Correo electrónico", _correoController, validarCorreo, Colors.pink.shade100),
                  _campo("Ciudad", _ciudadController, validarCiudad, Colors.yellow.shade100),

                  const SizedBox(height: 5),

                  ElevatedButton(
                    onPressed: _registrarPerfil,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                    ),
                    child: const Text("Registrar perfil", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Perfiles registrados",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // ============ LISTA FILTRADA DE PERFILES =============

            Expanded(
              child: ListView.builder(
                itemCount: _perfilesFiltrados.length,
                itemBuilder: (context, index) {
                  final perfil = _perfilesFiltrados[index];

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(perfil.nombre),
                      subtitle: Text("${perfil.correo}\n${perfil.telefono}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 🔵 BOTÓN EDITAR
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blueGrey),
                            onPressed: () => _editarPerfil(perfil),
                          ),

                          // 🔴 BOTÓN ELIMINAR
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await DatabaseHelper.instance.deleteProfile(perfil.id!);
                              await _cargarPerfiles();
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  // ================ WIDGET PARA CAMPOS =====================

  Widget _campo(String label, TextEditingController controller, Function validator, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextFormField(
        controller: controller,
        validator: (value) => validator(value),
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,

          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 6,
            horizontal: 8,
          ),
        ),
      ),
    );
  }

  // ================= VALIDACIONES =========================

  String? validarNombre(String? value) =>
      value == null || value.isEmpty ? "Ingrese un nombre" : null;

  String? validarEdad(String? value) =>
      value == null || value.isEmpty ? "Ingrese una edad" : null;

  String? validarTelefono(String? value) =>
      value == null || value.isEmpty ? "Ingrese un teléfono" : null;

  String? validarCorreo(String? value) =>
      value == null || value.isEmpty ? "Ingrese un correo" : null;

  String? validarCiudad(String? value) =>
      value == null || value.isEmpty ? "Ingrese una ciudad" : null;
}
