import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String nombre;
  final String rol;
  final String telefono;
  final DateTime fechaCreacion;
  final bool activo;

  UserModel({
    required this.id,
    required this.email,
    required this.nombre,
    required this.rol,
    required this.telefono,
    required this.fechaCreacion,
    required this.activo,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      nombre: data['nombre'] ?? '',
      rol: data['rol'] ?? 'empleado',
      telefono: data['telefono'] ?? '',
      fechaCreacion: (data['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
      activo: data['activo'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'nombre': nombre,
      'rol': rol,
      'telefono': telefono,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
      'activo': activo,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? nombre,
    String? rol,
    String? telefono,
    DateTime? fechaCreacion,
    bool? activo,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      nombre: nombre ?? this.nombre,
      rol: rol ?? this.rol,
      telefono: telefono ?? this.telefono,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      activo: activo ?? this.activo,
    );
  }
}