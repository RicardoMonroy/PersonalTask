import 'package:equatable/equatable.dart';

enum PlanType { free, paid }

class Plan extends Equatable {
  final String id;
  final String nombre;
  final PlanType tipo;
  final int nivel;
  final double? precioMensual;
  final double? precioAnual;

  const Plan({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.nivel,
    this.precioMensual,
    this.precioAnual,
  });

  @override
  List<Object?> get props => [id, nombre, tipo, nivel, precioMensual, precioAnual];
}
