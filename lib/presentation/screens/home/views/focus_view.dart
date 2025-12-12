import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../state/providers.dart';
import '../../../state/timer_notifier.dart';
import '../widgets/task_creation_sheet.dart';
import '../../../app/app_colors.dart';

class FocusView extends ConsumerWidget {
  const FocusView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerStateAsync = ref.watch(timerProvider);
    final timerState = timerStateAsync.asData?.value;
    final isRunning = timerState?.isRunning ?? false;
    
    final activeTask = timerState?.activeTask;
    final duration = timerState?.elapsed ?? Duration.zero;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Push Timer down
          const SizedBox(height: 64), 
          
          // Big Timer
          Text(
            _formatDuration(duration),
            style: TextStyle(
              fontSize: 80, 
              fontWeight: FontWeight.bold, 
              color: isRunning ? Colors.white : AppColors.textSecondary, // Dim if paused
              letterSpacing: -2,
            ),
          ),
          const SizedBox(height: 32),
          
          // Context Info (Task Name)
          if (activeTask != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                   Text(isRunning ? "WORKING" : "PAUSED", style: TextStyle(color: isRunning ? AppColors.danger : AppColors.secondary, fontSize: 12, fontWeight: FontWeight.bold)),
                   const SizedBox(width: 12),
                   Flexible(
                     child: Text(
                       activeTask.titulo, 
                       style: const TextStyle(color: Colors.white, fontSize: 16),
                       overflow: TextOverflow.ellipsis,
                     ),
                   ),
                ],
              ),
            )
          else 
             ElevatedButton(
               onPressed: () {
                 showModalBottomSheet(
                    context: context, 
                    isScrollControlled: true,
                    builder: (context) => const TaskCreationSheet()
                  );
               },
               child: const Text("Seleccionar o Crear Tarea"),
             ),

          const SizedBox(height: 48),

          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               if (activeTask != null) ...[
                  // Play/Pause Toggle
                  _ControlBtn(
                    icon: isRunning ? Icons.pause : Icons.play_arrow, 
                    color: isRunning ? AppColors.secondary : AppColors.primary,
                    onTap: () {
                       if (isRunning) {
                         ref.read(timerProvider.notifier).pauseTimer();
                       } else {
                         ref.read(timerProvider.notifier).startTimer(activeTask);
                       }
                    },
                  ),
                  const SizedBox(width: 24),
                  // Stop Button
                  _ControlBtn(
                    icon: Icons.stop, 
                    color: AppColors.surface,
                    iconColor: Colors.white,
                    onTap: () {
                         ref.read(timerProvider.notifier).stopTimer();
                      },
                    ),
                 ] else ...[
                     const SizedBox(height: 64),
                 ]
              ],
            ),
            
            const SizedBox(height: 48),
            
            // Recent Tasks History (Vertical Elegant List, Centered 80%)
            Align(
              alignment: Alignment.center,
              child: FractionallySizedBox(
                 widthFactor: 0.8,
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                      Text(
                        "Recientes", 
                        style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.7), fontWeight: FontWeight.bold)
                      ),
                      const SizedBox(height: 8),
                   ],
                 )
              ),
            ),
            // Reduced height to prevent overflow
            SizedBox(
              height: 300, // Reduced from 400 to prevent overflow
              child: FractionallySizedBox(
                widthFactor: 0.8,
                child: Consumer(
                  builder: (context, ref, _) {
                     final recentAsync = ref.watch(recentTasksProvider);
                     final pillarsAsync = ref.watch(pillarsProvider);
                
                     return recentAsync.when(
                       data: (tasks) {
                          if (tasks.isEmpty) {
                            return const Center(
                              child: Text("No hay historial reciente.", style: TextStyle(color: AppColors.textSecondary)),
                            );
                          }
                          
                          return ListView.separated(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: tasks.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                               final task = tasks[index];
                               final isFocused = activeTask?.id == task.id; // Matches active or paused task
                               
                               // Find pillar name
                               final pillarName = pillarsAsync.value?.firstWhere((p) => p.id == task.pilarId, orElse: () => pillarsAsync.value!.first).nombre ?? "General";
                               final pillarColorHex = pillarsAsync.value?.firstWhere((p) => p.id == task.pilarId).colorHex ?? "#FFFFFF";
                               Color pColor = AppColors.primary;
                               try { pColor = Color(int.parse(pillarColorHex.replaceFirst('#', '0xFF'))); } catch(_) {}
                
                               return InkWell(
                                 onTap: () {
                                    // Switch to this task (Auto stop others)
                                    ref.read(timerProvider.notifier).startTimer(task);
                                 },
                                 child: Container(
                                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                   decoration: BoxDecoration(
                                     color: isFocused ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
                                     borderRadius: BorderRadius.circular(12),
                                     border: isRunning && isFocused ? Border.all(color: AppColors.primary) : null,
                                   ),
                                   child: Row(
                                     children: [
                                       // Play/Pause small icon
                                       Container(
                                         padding: const EdgeInsets.all(8),
                                         decoration: BoxDecoration(
                                           color: pColor.withValues(alpha: 0.2),
                                           shape: BoxShape.circle,
                                         ),
                                         child: Icon(
                                           (isFocused && isRunning) ? Icons.pause : Icons.play_arrow, 
                                           color: pColor, size: 20
                                         ),
                                       ),
                                       const SizedBox(width: 16),
                                       Expanded(
                                         child: Column(
                                           crossAxisAlignment: CrossAxisAlignment.start,
                                           children: [
                                             Text(
                                               task.titulo, 
                                               style: TextStyle(
                                                 color: isFocused ? Colors.white : AppColors.textPrimary.withValues(alpha: 0.9),
                                                 fontWeight: FontWeight.bold,
                                                 fontSize: 14
                                               ),
                                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                             ),
                                             Text(
                                               pillarName, 
                                               style: TextStyle(color: pColor.withValues(alpha: 0.8), fontSize: 12),
                                             ),
                                           ],
                                         ),
                                       ),
                                       // Miniature Clock Icon on Right if Focused (Running or Paused)
                                       if (isFocused && isRunning) 
                                         Padding(
                                           padding: const EdgeInsets.only(left: 8.0),
                                           child: Icon(Icons.access_time_filled, color: AppColors.primary, size: 16),
                                         )
                                     ],
                                   ),
                                 ),
                               );
                            },
                          );
                       },
                       loading: () => const Center(child: CircularProgressIndicator()),
                       error: (err, _) => Center(child: Text("Error: $err", style: const TextStyle(color: Colors.red))),
                     );
                   }
                 ),
               ),
             ),
            const SizedBox(height: 32),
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

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color? iconColor;
  final VoidCallback onTap;

  const _ControlBtn({required this.icon, required this.color, this.iconColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80, height: 80, // Slightly bigger
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
             BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 8))
          ]
        ),
        child: Icon(icon, color: iconColor ?? Colors.black, size: 40),
      ),
    );
  }
}


