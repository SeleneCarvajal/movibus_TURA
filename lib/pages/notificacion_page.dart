import 'package:flutter/material.dart';

class NotificacionPage extends StatelessWidget {
  const NotificacionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificación'),
      ),
      body: const Center(
        child: Text(
          'Pantalla abierta desde notificación',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
