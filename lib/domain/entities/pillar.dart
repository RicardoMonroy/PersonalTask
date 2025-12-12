import 'package:equatable/equatable.dart';

class Pillar extends Equatable {
  final String id;
  final String workspaceId;
  final String nombre;
  final String code;
  final String colorHex;
  final String icono;
  final int orden;
  final bool activo;
  final DateTime creadoEn;
  final DateTime actualizadoEn;

  const Pillar({
    required this.id,
    required this.workspaceId,
    required this.nombre,
    required this.code,
    required this.colorHex,
    required this.icono,
    required this.orden,
    required this.activo,
    required this.creadoEn,
    required this.actualizadoEn,
  });

  Pillar copyWith({
    String? id,
    String? workspaceId,
    String? nombre,
    String? code,
    String? colorHex,
    String? icono,
    int? orden,
    bool? activo,
    DateTime? creadoEn,
    DateTime? actualizadoEn,
  }) {
    return Pillar(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      nombre: nombre ?? this.nombre,
      code: code ?? this.code,
      colorHex: colorHex ?? this.colorHex,
      icono: icono ?? this.icono,
      orden: orden ?? this.orden,
      activo: activo ?? this.activo,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    );
  }

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        nombre,
        code,
        colorHex,
        icono,
        orden,
        activo,
        creadoEn,
        actualizadoEn,
      ];
}
