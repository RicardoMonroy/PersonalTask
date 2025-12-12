import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../domain/entities/task.dart';
import '../../../state/providers.dart';

class TaskCreationSheet extends ConsumerStatefulWidget {
  const TaskCreationSheet({super.key});

  @override
  ConsumerState<TaskCreationSheet> createState() => _TaskCreationSheetState();
}

class _TaskCreationSheetState extends ConsumerState<TaskCreationSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  String? _selectedPillarId;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate() && _selectedPillarId != null) {
      setState(() => _isLoading = true);
      
      try {
        final workspaceId = ref.read(currentWorkspaceIdProvider);
        final newTask = Task(
          id: const Uuid().v4(),
          workspaceId: workspaceId,
          pilarId: _selectedPillarId!,
          titulo: _titleController.text,
          estado: TaskStatus.pending,
          prioridad: TaskPriority.medium,
          creadoEn: DateTime.now(),
          actualizadoEn: DateTime.now(),
        );

        await ref.read(tasksRepositoryProvider).createTask(newTask);
        
        // Invalidate tasks provider to refresh list
        ref.invalidate(tasksProvider);
        
        if (mounted) {
          Navigator.pop(context);
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } else if (_selectedPillarId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un pilar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pillarsAsync = ref.watch(pillarsProvider);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Nueva Tarea',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título de la tarea',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Escribe un título' : null,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            const Text('Pilar', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            pillarsAsync.when(
              data: (pillars) {
                if (pillars.isEmpty) {
                   return const Text('No hay pilares creados. Se creará uno por defecto.');
                }
                return SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: pillars.length,
                    itemBuilder: (context, index) {
                      final pillar = pillars[index];
                      final isSelected = pillar.id == _selectedPillarId;
                      // Parse color string #RRGGBB
                      Color color = Colors.grey;
                      try {
                        color = Color(int.parse(pillar.colorHex.replaceFirst('#', '0xFF')));
                      } catch (_) {}

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(pillar.nombre),
                          selected: isSelected,
                          selectedColor: color.withValues(alpha: 0.3),
                          onSelected: (selected) {
                            setState(() {
                              _selectedPillarId = selected ? pillar.id : null;
                            });
                          },
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, stack) => Text('Error: $err'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveTask,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Guardar Tarea'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
