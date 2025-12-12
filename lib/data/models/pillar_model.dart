import '../../domain/entities/pillar.dart';

class PillarModel extends Pillar {
  const PillarModel({
    required super.id,
    required super.workspaceId,
    required super.nombre,
    required super.code,
    required super.colorHex,
    required super.icono,
    required super.orden,
    required super.activo,
    required super.creadoEn,
    required super.actualizadoEn,
  });

  factory PillarModel.fromEntity(Pillar pillar) {
    return PillarModel(
      id: pillar.id,
      workspaceId: pillar.workspaceId,
      nombre: pillar.nombre,
      code: pillar.code,
      colorHex: pillar.colorHex,
      icono: pillar.icono,
      orden: pillar.orden,
      activo: pillar.activo,
      creadoEn: pillar.creadoEn,
      actualizadoEn: pillar.actualizadoEn,
    );
  }

  factory PillarModel.fromJson(Map<String, dynamic> json) {
    return PillarModel(
      id: json['id'],
      workspaceId: json['workspace_id'],
      nombre: json['name'],
      code: json['code'] ?? (json['name'] as String).substring(0, 3).toUpperCase(), // Fallback if migrating/seeding dynamic
      colorHex: json['color_hex'],
      icono: json['icon_name'],
      orden: json['sort_order'],
      activo: json['is_active'] == 1, // SQLite uses 0/1
      creadoEn: DateTime.parse(json['created_at']),
      actualizadoEn: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workspace_id': workspaceId,
      'name': nombre,
      'code': code,
      'color_hex': colorHex,
      'icon_name': icono,
      'sort_order': orden,
      'is_active': activo ? 1 : 0,
      'created_at': creadoEn.toIso8601String(),
      'updated_at': actualizadoEn.toIso8601String(),
    };
  }
}
