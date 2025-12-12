import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.nombre,
    super.fotoUrl,
    required super.creadoEn,
    super.ultimoAccesoEn,
  });

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      nombre: user.nombre,
      fotoUrl: user.fotoUrl,
      creadoEn: user.creadoEn,
      ultimoAccesoEn: user.ultimoAccesoEn,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      nombre: json['full_name'] ?? '',
      fotoUrl: json['avatar_url'],
      creadoEn: DateTime.parse(json['created_at']),
      ultimoAccesoEn: json['last_login_at'] != null ? DateTime.parse(json['last_login_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': nombre,
      'avatar_url': fotoUrl,
      'created_at': creadoEn.toIso8601String(),
      'last_login_at': ultimoAccesoEn?.toIso8601String(),
    };
  }
}
