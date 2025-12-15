import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  final ImagePicker _picker = ImagePicker();
  File? _imagen;

  Future<void> _tomarFoto() async {
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.camera,
    );

    if (foto != null) {
      final File imagen = File(foto.path);

      setState(() {
        _imagen = imagen;
      });

      await _guardarImagen(imagen);
    }
  }


  Future<void> _guardarImagen(File imagen) async {
    final directory = await getApplicationDocumentsDirectory();
    final String ruta = directory.path;

    final String nombreArchivo =
        'foto_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final File imagenGuardada = await imagen.copy(
      path.join(ruta, nombreArchivo),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Imagen guardada en:\n${imagenGuardada.path}'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _seleccionarDeGaleria() async {
    final XFile? img = await _picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() {
        _imagen = File(img.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Camera Page")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _imagen == null
              ? const Text("No hay imagen seleccionada")
              : Image.file(_imagen!, height: 200),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _tomarFoto,
                child: const Text("Tomar fotografía"),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _seleccionarDeGaleria,
                child: const Text("Abrir galería"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
