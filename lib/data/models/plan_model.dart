import '../../domain/entities/plan.dart';

class PlanModel extends Plan {
  const PlanModel({
    required super.id,
    required super.nombre,
    required super.tipo,
    required super.nivel,
    super.precioMensual,
    super.precioAnual,
  });

  factory PlanModel.fromEntity(Plan plan) {
    return PlanModel(
      id: plan.id,
      nombre: plan.nombre,
      tipo: plan.tipo,
      nivel: plan.nivel,
      precioMensual: plan.precioMensual,
      precioAnual: plan.precioAnual,
    );
  }

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'],
      nombre: json['name'],
      tipo: PlanType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => PlanType.free,
      ),
      nivel: json['level'],
      precioMensual: json['monthly_price'],
      precioAnual: json['yearly_price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': nombre,
      'type': tipo.name,
      'level': nivel,
      'monthly_price': precioMensual,
      'yearly_price': precioAnual,
    };
  }
}
