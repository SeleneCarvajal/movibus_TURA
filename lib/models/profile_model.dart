class ProfileModel {
  int? id;
  String nombre;
  String edad;
  String telefono;
  String correo;
  String ciudad;

  ProfileModel({
    this.id,
    required this.nombre,
    required this.edad,
    required this.telefono,
    required this.correo,
    required this.ciudad,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "nombre": nombre,
      "edad": edad,
      "telefono": telefono,
      "correo": correo,
      "ciudad": ciudad,
    };
  }

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map["id"],
      nombre: map["nombre"],
      edad: map["edad"],
      telefono: map["telefono"],
      correo: map["correo"],
      ciudad: map["ciudad"],
    );
  }
}
