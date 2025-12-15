import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final auth = AuthService();

  @override
  void dispose() {
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: "Correo"),
                validator: (value) {
                  if (value == null || !value.contains("@")) {
                    return "Correo inválido";
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Contraseña"),
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return "Debe tener mínimo 6 caracteres";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);

                  final error = await auth.registrar(
                    emailCtrl.text.trim(),
                    passCtrl.text.trim(),
                  );

                  if (error != null) {
                    messenger.showSnackBar(SnackBar(content: Text(error)));
                  } else {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text("Cuenta creada exitosamente"),
                      ),
                    );
                    navigator.pop(); // regresar al login
                  }
                },
                child: const Text("Registrar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
