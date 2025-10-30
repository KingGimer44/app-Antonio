import 'package:cloud_firestore/cloud_firestore.dart';

class TurnoModel {
  final String id;
  final String usuarioId;
  final String nombreUsuario;
  final String emailUsuario;
  final DateTime fecha;
  final DateTime horaInicio;
  final DateTime horaFin;
  final String ubicacion;
  final String descripcion;
  final String tipo;
  final String estado;
  final String creadoPor;
  final DateTime fechaCreacion;

  TurnoModel({
    required this.id,
    required this.usuarioId,
    required this.nombreUsuario,
    required this.emailUsuario,
    required this.fecha,
    required this.horaInicio,
    required this.horaFin,
    required this.ubicacion,
    required this.descripcion,
    required this.tipo,
    required this.estado,
    required this.creadoPor,
    required this.fechaCreacion,
  });

  factory TurnoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TurnoModel(
      id: doc.id,
      usuarioId: data['usuarioId'] ?? '',
      nombreUsuario: data['nombreUsuario'] ?? '',
      emailUsuario: data['emailUsuario'] ?? '',
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      horaInicio: (data['horaInicio'] as Timestamp?)?.toDate() ?? DateTime.now(),
      horaFin: (data['horaFin'] as Timestamp?)?.toDate() ?? DateTime.now(),
      ubicacion: data['ubicacion'] ?? '',
      descripcion: data['descripcion'] ?? '',
      tipo: data['tipo'] ?? 'guardia',
      estado: data['estado'] ?? 'pendiente',
      creadoPor: data['creadoPor'] ?? '',
      fechaCreacion: (data['fechaCreacion'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'usuarioId': usuarioId,
      'nombreUsuario': nombreUsuario,
      'emailUsuario': emailUsuario,
      'fecha': Timestamp.fromDate(fecha),
      'horaInicio': Timestamp.fromDate(horaInicio),
      'horaFin': Timestamp.fromDate(horaFin),
      'ubicacion': ubicacion,
      'descripcion': descripcion,
      'tipo': tipo,
      'estado': estado,
      'creadoPor': creadoPor,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }

  TurnoModel copyWith({
    String? id,
    String? usuarioId,
    String? nombreUsuario,
    String? emailUsuario,
    DateTime? fecha,
    DateTime? horaInicio,
    DateTime? horaFin,
    String? ubicacion,
    String? descripcion,
    String? tipo,
    String? estado,
    String? creadoPor,
    DateTime? fechaCreacion,
  }) {
    return TurnoModel(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      emailUsuario: emailUsuario ?? this.emailUsuario,
      fecha: fecha ?? this.fecha,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFin: horaFin ?? this.horaFin,
      ubicacion: ubicacion ?? this.ubicacion,
      descripcion: descripcion ?? this.descripcion,
      tipo: tipo ?? this.tipo,
      estado: estado ?? this.estado,
      creadoPor: creadoPor ?? this.creadoPor,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}