import 'package:flutter_test/flutter_test.dart';
import 'package:movibus_tura/models/profile_model.dart';

void main() {
  test('ProfileModel toMap convierte correctamente a Map', () {
    final profile = ProfileModel(
      id: 1,
      nombre: 'Sele',
      edad: '23',
      telefono: '1234567890',
      correo: 'sele@email.com',
      ciudad: 'CDMX',
    );

    final map = profile.toMap();

    expect(map['id'], 1);
    expect(map['nombre'], 'Sele');
    expect(map['edad'], '23');
    expect(map['telefono'], '1234567890');
    expect(map['correo'], 'sele@email.com');
    expect(map['ciudad'], 'CDMX');
  });

  test('ProfileModel fromMap crea correctamente el objeto', () {
    final map = {
      'id': 2,
      'nombre': 'Ana',
      'edad': '25',
      'telefono': '0987654321',
      'correo': 'ana@email.com',
      'ciudad': 'Guadalajara',
    };

    final profile = ProfileModel.fromMap(map);

    expect(profile.id, 2);
    expect(profile.nombre, 'Ana');
    expect(profile.edad, '25');
    expect(profile.telefono, '0987654321');
    expect(profile.correo, 'ana@email.com');
    expect(profile.ciudad, 'Guadalajara');
  });
}

