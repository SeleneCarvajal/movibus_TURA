import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/profile_model.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileModel profile;

  const EditProfilePage({super.key, required this.profile});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController nombreCtrl;
  late TextEditingController edadCtrl;
  late TextEditingController telefonoCtrl;
  late TextEditingController correoCtrl;
  late TextEditingController ciudadCtrl;

  @override
  void initState() {
    super.initState();
    nombreCtrl = TextEditingController(text: widget.profile.nombre);
    edadCtrl = TextEditingController(text: widget.profile.edad);
    telefonoCtrl = TextEditingController(text: widget.profile.telefono);
    correoCtrl = TextEditingController(text: widget.profile.correo);
    ciudadCtrl = TextEditingController(text: widget.profile.ciudad);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Editar Perfil")),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            TextField(
              controller: nombreCtrl,
              decoration: InputDecoration(labelText: "Nombre"),
            ),
            TextField(
              controller: edadCtrl,
              decoration: InputDecoration(labelText: "Edad"),
            ),
            TextField(
              controller: telefonoCtrl,
              decoration: InputDecoration(labelText: "Teléfono"),
            ),
            TextField(
              controller: correoCtrl,
              decoration: InputDecoration(labelText: "Correo"),
            ),
            TextField(
              controller: ciudadCtrl,
              decoration: InputDecoration(labelText: "Ciudad"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              child: Text("Guardar Cambios"),
              onPressed: () async {
                final navigator = Navigator.of(context);
                ProfileModel updated = ProfileModel(
                  id: widget.profile.id,
                  nombre: nombreCtrl.text,
                  edad: edadCtrl.text,
                  telefono: telefonoCtrl.text,
                  correo: correoCtrl.text,
                  ciudad: ciudadCtrl.text,
                );

                await DatabaseHelper.instance.updateProfile(updated);

                navigator.pop(); // Regresa y actualiza
              },
            ),
          ],
        ),
      ),
    );
  }
}
