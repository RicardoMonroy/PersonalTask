import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String nombre;
  final String? fotoUrl;
  final DateTime creadoEn;
  final DateTime? ultimoAccesoEn;

  const User({
    required this.id,
    required this.email,
    required this.nombre,
    this.fotoUrl,
    required this.creadoEn,
    this.ultimoAccesoEn,
  });

  @override
  List<Object?> get props => [id, email, nombre, fotoUrl, creadoEn, ultimoAccesoEn];
}
