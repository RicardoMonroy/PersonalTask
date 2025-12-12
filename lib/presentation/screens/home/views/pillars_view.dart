import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../state/providers.dart';
import '../../../state/timer_notifier.dart';
import '../../../../domain/entities/time_entry.dart';
import '../../../app/app_colors.dart';
import '../widgets/edit_task_dialog.dart';
import '../widgets/add_pillar_dialog.dart';
import '../widgets/edit_pillar_dialog.dart';
import 'package:uuid/uuid.dart';
import '../../../../domain/entities/task.dart';

// View for "Pillars" tab
class PillarsView extends ConsumerStatefulWidget {
  const PillarsView({super.key});

  @override
  ConsumerState<PillarsView> createState() => _PillarsViewState();
}

class _PillarsViewState extends ConsumerState<PillarsView> {
  String? _selectedPillarId;
  bool _isSidebarExpanded = true;
  bool _showAbout = false;

  @override
  Widget build(BuildContext context) {
    final pillarsAsync = ref.watch(pillarsProvider);
    final timerStateAsync = ref.watch(timerProvider);
    final timerState = timerStateAsync.asData?.value;
    final isRunning = timerState?.isRunning ?? false;
    final activeEntry = timerState?.activeEntry;

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Responsive Logic
              bool efficientExpanded = _isSidebarExpanded;
              if (constraints.maxWidth < 900) {
                 efficientExpanded = false;
              }

              final sidebarWidth = efficientExpanded ? 280.0 : 80.0;

              return Row(
                children: [
                  // Sidebar
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: sidebarWidth,
                    color: AppColors.background,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         // Header with Toggle
                         Padding(
                           padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                           child: Row(
                             children: [
                               if (efficientExpanded)
                                 const Expanded(child: Text("Categorías", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
                               IconButton(
                                 icon: Icon(efficientExpanded ? Icons.menu_open : Icons.menu, color: AppColors.textSecondary),
                                 onPressed: () {
                                   setState(() {
                                     _isSidebarExpanded = !_isSidebarExpanded;
                                   });
                                 },
                               ),
                             ],
                           ),
                         ),
                         
                         // Pillars List
                         Expanded(
                           child: pillarsAsync.when(
                              data: (pillars) {
                                 if (_selectedPillarId == null && !_showAbout && pillars.isNotEmpty) {
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                       setState(() => _selectedPillarId = pillars.first.id);
                                    });
                                 }
          
                                 return ListView.builder(
                                   itemCount: pillars.length,
                                   itemBuilder: (context, index) {
                                     final pillar = pillars[index];
                                     final isSelected = pillar.id == _selectedPillarId && !_showAbout;
                                     Color pColor = AppColors.primary;
                                     try { pColor = Color(int.parse(pillar.colorHex.replaceFirst('#', '0xFF'))); } catch (_) {}
          
                                     return InkWell(
                                       onTap: () => setState(() { 
                                         _selectedPillarId = pillar.id;
                                         _showAbout = false;
                                       }),
                                       child: Container(
                                         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                         color: isSelected ? AppColors.surface : null,
                                         child: Row(
                                           mainAxisAlignment: efficientExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
                                           children: [
                                             Tooltip(
                                               message: pillar.nombre,
                                               child: Icon(
                                                  _getIconData(pillar.icono), 
                                                  color: pColor,
                                                  size: efficientExpanded ? 24 : 28,
                                               ),
                                             ),
                                             if (efficientExpanded) ...[
                                               const SizedBox(width: 12),
                                               Expanded(
                                                 child: Column(
                                                   crossAxisAlignment: CrossAxisAlignment.start,
                                                   children: [
                                                     Text(
                                                       pillar.nombre, 
                                                       style: TextStyle(
                                                         color: isSelected ? Colors.white : AppColors.textSecondary,
                                                         fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                                         fontSize: 16,
                                                       ),
                                                       maxLines: 1, overflow: TextOverflow.ellipsis,
                                                     ),
                                                     Text(
                                                       pillar.code, 
                                                        style: TextStyle(
                                                         color: pColor.withValues(alpha: 0.6),
                                                         fontSize: 11,
                                                       )
                                                     ),
                                                   ],
                                                 ),
                                               ),
                                               PopupMenuButton<String>(
                                                 icon: const Icon(Icons.more_vert, color: AppColors.textSecondary, size: 20),
                                                 color: AppColors.surface,
                                                 tooltip: "Opciones",
                                                 onSelected: (value) {
                                                   if (value == 'config') {
                                                      showDialog(
                                                       context: context,
                                                       builder: (context) => EditPillarDialog(pillar: pillar),
                                                     );
                                                   } else if (value == 'delete') {
                                                     showDialog(
                                                       context: context,
                                                       builder: (context) => AlertDialog(
                                                         backgroundColor: AppColors.surface,
                                                         title: const Text("Eliminar Categoría", style: TextStyle(color: Colors.white)),
                                                         content: const Text(
                                                           "ADVERTENCIA: Se eliminarán todos los tracks, el historial de tiempo y las subtareas asociadas a esta categoría. Esta acción NO se puede deshacer.",
                                                           style: TextStyle(color: AppColors.textSecondary)
                                                         ),
                                                         actions: [
                                                           TextButton(
                                                             onPressed: () => Navigator.pop(context), 
                                                             child: const Text("Cancelar", style: TextStyle(color: Colors.white))
                                                           ),
                                                           TextButton(
                                                             onPressed: () {
                                                               Navigator.pop(context); // Close dialog
                                                               ref.read(tasksRepositoryProvider).deletePillar(pillar.id);
                                                               ref.invalidate(pillarsProvider); // Refresh list
                                                               setState(() => _selectedPillarId = null); // Reset selection
                                                             }, 
                                                             child: const Text("Eliminar", style: TextStyle(color: AppColors.danger))
                                                           ),
                                                         ],
                                                       )
                                                     );
                                                   }
                                                 },
                                                 itemBuilder: (context) => [
                                                   const PopupMenuItem(
                                                     value: 'config',
                                                     child: Row(
                                                       children: [
                                                         Icon(Icons.settings, size: 18, color: AppColors.textSecondary),
                                                         SizedBox(width: 8),
                                                         Text("Configurar", style: TextStyle(color: Colors.white)),
                                                       ],
                                                     )
                                                   ),
                                                   const PopupMenuItem(
                                                     value: 'delete',
                                                     child: Row(
                                                       children: [
                                                         Icon(Icons.delete, size: 18, color: AppColors.danger),
                                                         SizedBox(width: 8),
                                                         Text("Eliminar", style: TextStyle(color: AppColors.danger)),
                                                       ],
                                                     )
                                                   ),
                                                 ],
                                               )
                                             ]
                                           ],
                                         ),
                                       ),
                                     );
                                   },
                                 );
                              },
                              loading: () => const Center(child: CircularProgressIndicator()),
                              error: (err, _) => const SizedBox(),
                           ),
                         ),
                         
                         // About Section
                         InkWell(
                            onTap: () => setState(() {
                              _showAbout = true;
                              _selectedPillarId = null; // Deselect pillar
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              color: _showAbout ? AppColors.surface : null,
                              child: Row(
                                mainAxisAlignment: efficientExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.info_outline, color: _showAbout ? Colors.white : AppColors.textSecondary, size: efficientExpanded ? 24 : 28),
                                  if (efficientExpanded) ...[
                                    const SizedBox(width: 12),
                                    Text("Acerca de", style: TextStyle(color: _showAbout ? Colors.white : AppColors.textSecondary, fontWeight: _showAbout ? FontWeight.bold : FontWeight.normal, fontSize: 16)),
                                  ]
                                ],
                              ),
                            ),
                         ),
                         const Divider(color: AppColors.surface, height: 1),

                         // Footer Add Button
                         Padding(
                           padding: const EdgeInsets.all(16.0),
                           child: SizedBox(
                             width: double.infinity,
                             child: efficientExpanded 
                             ? ElevatedButton(
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: AppColors.primary,
                                 foregroundColor: Colors.white,
                               ),
                               onPressed: () {
                                  showDialog(
                                    context: context, 
                                    builder: (context) => const AddPillarDialog(),
                                  );
                               },  
                               child: const Text("+ Añadir Categoría"),
                             )
                             : IconButton.filled(
                               style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                               onPressed: () {
                                  showDialog(
                                    context: context, 
                                    builder: (context) => const AddPillarDialog(),
                                  );
                               },
                               icon: const Icon(Icons.add, color: Colors.white),
                               tooltip: "Añadir Categoría",
                             ),
                           ),
                         )
                      ],
                    ),
                  ),
                  
                  // Divider
                  VerticalDivider(width: 1, color: AppColors.surface),
          
                  // Main Content: Tasks (Tracks) + Timer Bar OR About View
                  Expanded(
                    child: Column(
                      children: [
                        // Persistent Timer Header (Now inside Content Column)
                        if (isRunning && activeEntry != null)
                           _ActiveTimerHeader(entry: activeEntry, elapsed: timerState?.elapsed ?? Duration.zero),

                        Expanded(
                          child: _showAbout 
                           ? const _AboutView()
                           : (_selectedPillarId == null 
                             ? const Center(child: Text("Selecciona una categoría", style: TextStyle(color: AppColors.textSecondary)))
                             : _TasksList(pillarId: _selectedPillarId!)
                           ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
          ),
        ),
      ],
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'work': return Icons.work;
      case 'code': return Icons.terminal;
      case 'school': return Icons.school;
      case 'health': return Icons.favorite;
      case 'fitness': return Icons.fitness_center;
      case 'home': return Icons.home;
      case 'kitchen': return Icons.restaurant;
      case 'games': return Icons.sports_esports;
      case 'pets': return Icons.pets;
      case 'movie': return Icons.movie;
      case 'tv': return Icons.tv;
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

class _AboutView extends StatelessWidget {
  const _AboutView();

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      // Try external browser first
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Cannot launch URL: $url');
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Acerca de", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          const Text(
            "Personal Task es una herramienta diseñada para ayudarte a entender y optimizar en qué inviertes tu tiempo.",
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.5)
          ),
          const SizedBox(height: 32),
          
          _buildSectionTitle("Creado por"),
          const SizedBox(height: 8),
          const Text("Ricardo Monroy", style: TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 24),

          _buildSectionTitle("Contacto & Feedback"),
          const SizedBox(height: 8),
          const Text(
            "¿Tienes sugerencias o encontraste un error? Me encantaría escucharte.",
            style: TextStyle(color: AppColors.textSecondary, height: 1.5)
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _launchUrl('mailto:rmonroy.developer@gmail.com?subject=Feedback Personal Task'),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.email, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text("rmonroy.developer@gmail.com", style: TextStyle(color: AppColors.primary, fontSize: 16, decoration: TextDecoration.underline)),
              ],
            ),
          ),
          const SizedBox(height: 48),

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.coffee, color: Colors.amber, size: 28),
                    SizedBox(width: 12),
                    Text("¿Te gusta la aplicación?", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  "Esta aplicación es completamente gratuita. Si te ha sido útil y deseas apoyar su desarrollo o simplemente invitarme un café, puedes hacerlo a través de una donación voluntaria.",
                  style: TextStyle(color: AppColors.textSecondary, height: 1.5)
                ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF003087), // PayPal Blueish
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
                    onPressed: () => _launchUrl('https://paypal.me/rmonroyrodriguez'),
                    icon: const Icon(Icons.favorite),
                    label: const Text("Invítame un café (PayPal)"),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    "No es obligatorio, pero se agradece mucho ❤️",
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(), 
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)
    );
  }
}

class _ActiveTimerHeader extends ConsumerWidget {
  final TimeEntry entry;
  final Duration elapsed;

  const _ActiveTimerHeader({required this.entry, required this.elapsed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTaskAsync = ref.watch(tasksProvider(null)).whenData((tasks) {
       try {
         return tasks.firstWhere((t) => t.id == entry.tareaId);
       } catch (_) {
         return null;
       }
    });

    return Container(
      width: double.infinity,
      color: AppColors.primary.withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.timer, color: AppColors.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Tarea en curso:", style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold)),
                Text(
                  activeTaskAsync.value?.titulo ?? "Cargando...",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            _formatDuration(elapsed),
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Monospace'),
          ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: () => ref.read(timerProvider.notifier).stopTimer(),
            icon: const Icon(Icons.stop_circle, color: Colors.red),
            tooltip: "Detener",
          )
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "${twoDigits(d.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }
}

class _TasksList extends ConsumerStatefulWidget {
  final String pillarId;
  const _TasksList({required this.pillarId});

  @override
  ConsumerState<_TasksList> createState() => _TasksListState();
}

class _TasksListState extends ConsumerState<_TasksList> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    final workspaceId = ref.read(currentWorkspaceIdProvider);
    if (workspaceId == null) return;

    final newTask = Task(
      id: const Uuid().v4(), 
      workspaceId: workspaceId, 
      pilarId: widget.pillarId, 
      titulo: title, 
      estado: TaskStatus.pending, 
      prioridad: TaskPriority.medium, 
      creadoEn: DateTime.now(), 
      actualizadoEn: DateTime.now()
    );

    try {
      await ref.read(tasksRepositoryProvider).createTask(newTask);
      _controller.clear();
      // Invalidate provider to refresh list
      ref.invalidate(tasksProvider);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider(widget.pillarId));

    return Column(
      children: [
        // Header
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text("Tracks para Proyectos", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))
          ),
        ),
        
        // Input
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: "Añadir nuevo track...",
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                onPressed: _addTask,
                child: const Text("Añadir"),
              )
            ],
          ),
        ),
        
        const SizedBox(height: 24),

        // List
        Expanded(
          child: tasksAsync.when(
            data: (tasks) {
               if (tasks.isEmpty) return const Center(child: Text("No hay tracks", style: TextStyle(color: AppColors.textSecondary)));
               
               return ListView.separated(
                 padding: const EdgeInsets.all(16),
                 itemCount: tasks.length,
                 separatorBuilder: (context, index) => const SizedBox(height: 12),
                 itemBuilder: (context, index) => _TaskCard(task: tasks[index]),
               );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text("Error: $err")),
          ),
        ),
      ],
    );
  }
}

class _TaskCard extends ConsumerWidget {
  final dynamic task; // Using dynamic or Task type.
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider).asData?.value;
    final isRunning = timerState?.activeEntry?.tareaId == task.id;

    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isRunning ? const BorderSide(color: AppColors.primary) : BorderSide.none,
      ),
      elevation: 0,
      margin: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: isRunning ? AppColors.secondary.withValues(alpha: 0.2) : AppColors.background,
            ),
            icon: Icon(
              isRunning ? Icons.pause : Icons.play_arrow,
              color: isRunning ? AppColors.secondary : Colors.white.withValues(alpha: 0.7),
            ),
            onPressed: () {
               if (isRunning) {
                 ref.read(timerProvider.notifier).stopTimer();
               } else {
                 ref.read(timerProvider.notifier).startTimer(task);
               }
            },
          ),
          title: Text(task.titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          trailing: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
            color: AppColors.surface,
            onSelected: (value) {
              if (value == 'edit' || value == 'checklist') {
                showDialog(
                  context: context, 
                  builder: (context) => EditTaskDialog(task: task)
                );
              } else if (value == 'delete') {
                // Delete logic shared with dialog or just call repo
                ref.read(tasksRepositoryProvider).deleteTask(task.id);
                ref.invalidate(tasksProvider);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text("Editar Nombre", style: TextStyle(color: Colors.white))),
              const PopupMenuItem(value: 'checklist', child: Text("Checklist / Subtareas", style: TextStyle(color: Colors.white))),
              const PopupMenuItem(value: 'delete', child: Text("Eliminar", style: TextStyle(color: AppColors.danger))),
            ],
          ),
          children: [
            FutureBuilder<int>(
              future: ref.watch(timeEntriesRepositoryProvider).getTotalDurationForTask(task.id),
              builder: (context, snapshot) {
                final totalSeconds = snapshot.data ?? 0;
                // Add current session if running
                final currentSession = isRunning ? (timerState?.elapsed.inSeconds ?? 0) : 0;
                final total = totalSeconds + currentSession;
                
                final duration = Duration(seconds: total);
                final h = duration.inHours;
                final m = duration.inMinutes.remainder(60);
                
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                       const Icon(Icons.access_time, size: 16, color: AppColors.primary),
                       const SizedBox(width: 8),
                       Text(
                         "Tiempo invertido: ${h}h ${m}m", 
                         style: const TextStyle(color: AppColors.textSecondary)
                       ),
                    ],
                  ),
                );
              }
            ),
            
            // Checklist Preview
            _TaskStepsList(taskId: task.id),
          ],
        ),
      ),
    );
  }
}

class _TaskStepsList extends ConsumerStatefulWidget {
  final String taskId;
  const _TaskStepsList({required this.taskId});

  @override
  ConsumerState<_TaskStepsList> createState() => _TaskStepsListState();
}

class _TaskStepsListState extends ConsumerState<_TaskStepsList> {
  // We'll use a local Future to control refresh
  late Future<List<dynamic>> _stepsFuture;

  @override
  void initState() {
    super.initState();
    _loadSteps();
  }

  void _loadSteps() {
    _stepsFuture = ref.read(tasksRepositoryProvider).getSteps(widget.taskId);
  }

  Future<void> _toggleStep(dynamic step, bool value) async {
    // Optimistic UI update could be complex with FutureBuilder.
    // Simpler: await update then setState to reload.
    await ref.read(tasksRepositoryProvider).updateStep(step.copyWith(isCompleted: value));
    setState(() {
      _loadSteps();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _stepsFuture,
      builder: (context, snapshot) {
         if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
           return const SizedBox();
         }
         final steps = snapshot.data as List;
         
         return Column(
           children: [
             const Divider(color: AppColors.background),
             Padding(
               padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
               child: Align(
                 alignment: Alignment.centerLeft,
                 child: Text("Subtareas (${steps.where((s) => s.isCompleted).length}/${steps.length})", 
                   style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)
                 )
               ),
             ),
             ...steps.map((step) => CheckboxListTile(
                 dense: true,
                 contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                 controlAffinity: ListTileControlAffinity.leading,
                 activeColor: AppColors.primary,
                 checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                 value: step.isCompleted,
                 title: Text(
                   step.title, 
                   style: TextStyle(
                     color: step.isCompleted ? AppColors.textSecondary : Colors.white,
                     decoration: step.isCompleted ? TextDecoration.lineThrough : null,
                     fontSize: 14
                   )
                 ),
                 onChanged: (val) {
                    if (val != null) _toggleStep(step, val);
                 },
               )
             ),
             const SizedBox(height: 8),
           ],
         );
      },
    );
  }
}
