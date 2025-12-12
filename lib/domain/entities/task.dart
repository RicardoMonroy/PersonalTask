import 'package:equatable/equatable.dart';

enum TaskStatus { pending, inProgress, completed, archived }
enum TaskPriority { low, medium, high }

class Task extends Equatable {
  final String id;
  final String workspaceId;
  final String pilarId;
  final String titulo;
  final String? descripcion;
  final TaskStatus estado;
  final TaskPriority prioridad;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? fechaVencimiento;
  final bool archivada;

  const Task({
    required this.id,
    required this.workspaceId,
    required this.pilarId,
    required this.titulo,
    this.descripcion,
    required this.estado,
    required this.prioridad,
    required this.creadoEn,
    required this.actualizadoEn,
    this.fechaVencimiento,
    this.archivada = false,
  });

  @override
  List<Object?> get props => [
        id,
        workspaceId,
        pilarId,
        titulo,
        descripcion,
        estado,
        prioridad,
        creadoEn,
        actualizadoEn,
        fechaVencimiento,
        archivada,
      ];
}
