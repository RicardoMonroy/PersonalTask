import 'package:equatable/equatable.dart';

class PlanLimits extends Equatable {
  final String id;
  final String planId;
  final int? maxPilares;
  final int? maxTareasActivas;
  final int? maxWorkspacesPorUsuario;
  final int? maxMiembrosPorWorkspace;

  const PlanLimits({
    required this.id,
    required this.planId,
    this.maxPilares,
    this.maxTareasActivas,
    this.maxWorkspacesPorUsuario,
    this.maxMiembrosPorWorkspace,
  });

  @override
  List<Object?> get props => [
        id,
        planId,
        maxPilares,
        maxTareasActivas,
        maxWorkspacesPorUsuario,
        maxMiembrosPorWorkspace,
      ];
}
