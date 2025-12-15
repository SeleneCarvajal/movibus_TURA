class Destino {
  final int id;
  final String nombre;

  Destino({
    required this.id,
    required this.nombre,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
  };

  factory Destino.fromJson(Map<String, dynamic> json) {
    return Destino(
      id: json['id'],
      nombre: json['nombre'],
    );
  }
}
