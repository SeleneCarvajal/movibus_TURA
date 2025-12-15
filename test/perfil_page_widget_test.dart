import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movibus_tura/pages/perfil_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  // Inicialización obligatoria para tests
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets(
    'Se muestra el AppBar con el título Registro de perfil',
        (WidgetTester tester) async {

      // Tamaño de pantalla mayor para evitar overflow
      await tester.binding.setSurfaceSize(const Size(1080, 1920));

      await tester.pumpWidget(
        const MaterialApp(
          home: PerfilPage(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Registro de perfil'), findsOneWidget);
    },
  );
}

