import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movibus_tura/pages/perfil_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets(
    'Verifica que el botón Registrar perfil se muestre correctamente',
        (WidgetTester tester) async {

      await tester.binding.setSurfaceSize(const Size(1080, 1920));

      await tester.pumpWidget(
        const MaterialApp(
          home: PerfilPage(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Registrar perfil'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    },
  );
}
