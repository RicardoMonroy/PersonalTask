import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../domain/entities/pillar.dart';
import '../../../state/providers.dart';
import '../../../app/app_colors.dart';

class AddPillarDialog extends ConsumerStatefulWidget {
  const AddPillarDialog({super.key});

  @override
  ConsumerState<AddPillarDialog> createState() => _AddPillarDialogState();
}

class _AddPillarDialogState extends ConsumerState<AddPillarDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  
  String _selectedIcon = 'work';
  String _selectedColor = '#3B82F6'; // Default Blue

  final List<String> _icons = [
    'work', 'code', 'school', 'health', 'fitness', 
    'home', 'kitchen', 'games', 'pets', 'movie', 
    'tv', 'music', 'art', 'social', 'travel', 'money',
    'walk', 'bed', 'rest', 'car', 'bike', 'therapy'
  ];
  final List<String> _colors = ['#3B82F6', '#EF4444', '#F59E0B', '#10B981', '#8B5CF6', '#EC4899', '#6366F1', '#14B8A6'];

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _generateCode(String name) {
    if (_codeController.text.isEmpty && name.isNotEmpty) {
      String code = name.length >= 4 ? name.substring(0, 4) : name;
      code = code.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
      _codeController.text = code;
    }
  }

  Future<void> _savePillar() async {
    if (_formKey.currentState!.validate()) {
      try {
        final repo = ref.read(tasksRepositoryProvider);
        final workspaceId = ref.read(currentWorkspaceIdProvider);

        final newPillar = Pillar(
          id: const Uuid().v4(),
          workspaceId: workspaceId,
          nombre: _nameController.text,
          code: _codeController.text.toUpperCase(),
          colorHex: _selectedColor,
          icono: _selectedIcon,
          orden: 10, 
          activo: true,
          creadoEn: DateTime.now(),
          actualizadoEn: DateTime.now(),
        );

        await repo.createPillar(newPillar);
        ref.invalidate(pillarsProvider);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error al guardar: $e"), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: SizedBox(
            width: 400, // Limit width for better layout on desktop
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Nueva Categoría", 
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: AppColors.textSecondary)
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Name
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Nombre",
                      labelStyle: TextStyle(color: AppColors.textSecondary),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textSecondary)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
                    ),
                    validator: (val) => val == null || val.isEmpty ? "Requerido" : null,
                    onChanged: (val) => _generateCode(val),
                  ),
                  const SizedBox(height: 16),

                  // Code
                  TextFormField(
                    controller: _codeController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Código (4 letras)",
                      labelStyle: TextStyle(color: AppColors.textSecondary),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.textSecondary)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
                    ),
                    validator: (val) => val == null || val.isEmpty ? "Requerido" : null,
                  ),
                  const SizedBox(height: 24),

                  // Icons
                  const Text("Icono", style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: _icons.map((icon) {
                      final isSelected = _selectedIcon == icon;
                      return InkWell(
                        onTap: () => setState(() => _selectedIcon = icon),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary.withValues(alpha: 0.2) : AppColors.background,
                            shape: BoxShape.circle,
                            border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
                          ),
                          child: Icon(_getIconData(icon), color: Colors.white, size: 24),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Colors
                  const Text("Color", style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: _colors.map((color) {
                      final isSelected = _selectedColor == color;
                      final c = Color(int.parse(color.replaceFirst('#', '0xFF')));
                      return InkWell(
                         onTap: () => setState(() => _selectedColor = color),
                         child: Container(
                           width: 36, height: 36,
                           decoration: BoxDecoration(
                             color: c,
                             shape: BoxShape.circle,
                            border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
                           ),
                         ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),
                  
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _savePillar,
                    child: const Text("Crear Categoría"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'work': return Icons.work;
      case 'code': return Icons.terminal; // Dev
      case 'school': return Icons.school; // Study
      case 'health': return Icons.favorite;
      case 'fitness': return Icons.fitness_center; // Gym/Exercise
      case 'home': return Icons.home;
      case 'kitchen': return Icons.restaurant; // Cooking
      case 'games': return Icons.sports_esports; // Video games
      case 'pets': return Icons.pets;
      case 'movie': return Icons.movie; // Cinema
      case 'tv': return Icons.tv; // Series
      case 'music': return Icons.music_note;
      case 'art': return Icons.palette;
      case 'social': return Icons.people;
      case 'travel': return Icons.flight;
      case 'money': return Icons.attach_money;
      
      case 'walk': return Icons.directions_walk;
      case 'bed': return Icons.bed;
      case 'rest': return Icons.weekend;
      case 'car': return Icons.directions_car;
      case 'bike': return Icons.two_wheeler;
      case 'therapy': return Icons.self_improvement;
      
      default: return Icons.category;
    }
  }
}
