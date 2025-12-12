import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/entities/task.dart';
import '../../../state/providers.dart';
import '../../../app/app_colors.dart';
import 'package:uuid/uuid.dart';
import '../../../../domain/entities/task_step.dart';

class EditTaskDialog extends ConsumerStatefulWidget {
  final Task task;
  const EditTaskDialog({super.key, required this.task});

  @override
  ConsumerState<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends ConsumerState<EditTaskDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  final TextEditingController _newStepController = TextEditingController();
  
  List<TaskStep> _steps = [];
  bool _isLoadingSteps = true;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.titulo);
    _descController = TextEditingController(text: widget.task.descripcion ?? '');
    _loadSteps();
  }

  Future<void> _loadSteps() async {
    final repo = ref.read(tasksRepositoryProvider);
    final steps = await repo.getSteps(widget.task.id);
    if (mounted) {
      setState(() {
        _steps = steps;
        _isLoadingSteps = false;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _newStepController.dispose();
    super.dispose();
  }

  Future<void> _addStep() async {
    if (_newStepController.text.trim().isEmpty) return;
    
    try {
      final repo = ref.read(tasksRepositoryProvider);
      final newStep = TaskStep(
        id: const Uuid().v4(),
        taskId: widget.task.id,
        title: _newStepController.text.trim(),
        isCompleted: false,
        createdAt: DateTime.now(),
      );

      await repo.createStep(newStep);
      _newStepController.clear();
      await _loadSteps();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al añadir paso: $e (Intenta reiniciar la app)"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _toggleStep(TaskStep step, bool? value) async {
    if (value == null) return;
    final repo = ref.read(tasksRepositoryProvider);
    final updatedStep = step.copyWith(isCompleted: value);
    
    // Optimistic update
    setState(() {
      final index = _steps.indexWhere((s) => s.id == step.id);
      if (index != -1) {
        _steps[index] = updatedStep;
      }
    });

    await repo.updateStep(updatedStep);
  }

  Future<void> _deleteStep(String stepId) async {
    final repo = ref.read(tasksRepositoryProvider);
    
    // Optimistic update
    setState(() {
      _steps.removeWhere((s) => s.id == stepId);
    });

    await repo.deleteStep(stepId);
  }

  Future<void> _updateTask() async {
    final updatedTask = Task(
      id: widget.task.id,
      workspaceId: widget.task.workspaceId,
      pilarId: widget.task.pilarId,
      titulo: _titleController.text,
      descripcion: _descController.text.isEmpty ? null : _descController.text,
      estado: widget.task.estado,
      prioridad: widget.task.prioridad,
      creadoEn: widget.task.creadoEn,
      actualizadoEn: DateTime.now(),
      archivada: widget.task.archivada,
    );

    await ref.read(tasksRepositoryProvider).updateTask(updatedTask);
    ref.invalidate(tasksProvider);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _deleteTask() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Eliminar track"),
        content: const Text("¿Estás seguro de eliminar este track?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Eliminar", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(tasksRepositoryProvider).deleteTask(widget.task.id);
      ref.invalidate(tasksProvider);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 800),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text("Editar Track", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              TextField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Nombre del track",
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(),
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),

              // Checklist Section
              const Text("Checklist", style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              
              // New Step Input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newStepController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Nueva subtarea...",
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _addStep(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _addStep, 
                    icon: const Icon(Icons.add_circle, color: AppColors.primary),
                  )
                ],
              ),
              const SizedBox(height: 8),

              // Step List
              Flexible(
                child: _isLoadingSteps 
                  ? const Center(child: CircularProgressIndicator())
                  : _steps.isEmpty 
                     ? const Padding(padding: EdgeInsets.all(8.0), child: Text("No hay subtareas", style: TextStyle(color: AppColors.textSecondary, fontStyle: FontStyle.italic)))
                     : ListView.builder(
                         shrinkWrap: true,
                         itemCount: _steps.length,
                         itemBuilder: (context, index) {
                           final step = _steps[index];
                           return ListTile(
                             contentPadding: EdgeInsets.zero,
                             leading: Checkbox(
                               value: step.isCompleted, 
                               activeColor: AppColors.primary,
                               onChanged: (val) => _toggleStep(step, val)
                             ),
                             title: Text(
                               step.title, 
                               style: TextStyle(
                                 color: step.isCompleted ? AppColors.textSecondary : Colors.white,
                                 decoration: step.isCompleted ? TextDecoration.lineThrough : null,
                               )
                             ),
                             trailing: IconButton(
                               icon: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                               onPressed: () => _deleteStep(step.id),
                             ),
                           );
                         },
                       ),
              ),

              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _deleteTask, 
                    icon: const Icon(Icons.delete, color: AppColors.danger), 
                    label: const Text("Eliminar", style: TextStyle(color: AppColors.danger))
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                    onPressed: _updateTask,
                    child: const Text("Guardar"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
