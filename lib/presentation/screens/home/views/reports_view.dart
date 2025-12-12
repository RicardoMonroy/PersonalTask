import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_colors.dart';
import '../../../state/providers.dart';
import '../../../../domain/entities/pillar.dart';

class ReportsView extends ConsumerStatefulWidget {
  const ReportsView({super.key});

  @override
  ConsumerState<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends ConsumerState<ReportsView> {

  @override
  Widget build(BuildContext context) {
    // workspaceId is unused here as providers handle it internally
    final pillarsAsync = ref.watch(pillarsProvider);
    final selectedRange = ref.watch(reportRangeTypeProvider);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Reportes", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              // Range Selector
              SegmentedButton<ReportRangeType>(
                segments: const [
                  ButtonSegment(value: ReportRangeType.week, label: Text('Semana')),
                  ButtonSegment(value: ReportRangeType.month, label: Text('Mes')),
                  ButtonSegment(value: ReportRangeType.year, label: Text('Año')),
                ],
                selected: {selectedRange},
                onSelectionChanged: (Set<ReportRangeType> newSelection) {
                  ref.read(reportRangeTypeProvider.notifier).set(newSelection.first);
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) return AppColors.primary;
                    return Colors.transparent;
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) return Colors.white;
                    return AppColors.textSecondary;
                  }),
                  side: WidgetStateProperty.all(BorderSide(color: AppColors.textSecondary.withValues(alpha: 0.5))),
                ),
              )
            ],
          ),
          const SizedBox(height: 24),

          // Daily Focus Chart
          const _DailyFocusChart(),
          
          const SizedBox(height: 24),

          // Pillar Distribution Chart
          pillarsAsync.when(
            data: (pillars) => _PillarDistributionChart(pillars: pillars),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_,__) => const SizedBox(),
          ),

          const SizedBox(height: 24),

          // Detailed List
          const _DetailedTimeList(),
        ],
      ),
    );
  }
}

class _DailyFocusChart extends ConsumerWidget {
  const _DailyFocusChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rangeType = ref.watch(reportRangeTypeProvider);
    final rangeData = ref.watch(dailyFocusProvider);
    final rangeDates = ref.watch(reportDateRangeProvider);

    return rangeData.when(
      data: (data) {
         final start = rangeDates.$1;
         final end = rangeDates.$2;
         final daysCount = end.difference(start).inDays + 1;
         
         // For Week: Show 7 days.
         // For Month: Show 30 days? Or weeks? Let's show days for now, it's dense but scrollable/fit?
         // For Year: Showing 365 bars is impossible. Need to Aggregate by Month.
         
         if (rangeType == ReportRangeType.year) {
           return _buildMonthlyChart(data);
         }
         
         // Build Daily Bars
         final List<BarChartGroupData> barGroups = [];
         double maxY = 0;

         // Determine stride to prevent overcrowding labels
         int labelStride = 1;
         if (daysCount > 15) labelStride = 5;

         for (int i = 0; i < daysCount; i++) {
            final day = start.add(Duration(days: i));
            // Key from DB is YYYY-MM-DD 00:00:00 (due to DateTime.parse of date string)
            // We need to match loose date.
            final key = data.keys.firstWhere(
              (k) => k.year == day.year && k.month == day.month && k.day == day.day,
              orElse: () => DateTime(0),
            );
            
            double seconds = 0;
            if (key.year != 0) {
              seconds = data[key]!;
            }
            final hours = seconds / 3600;
            if (hours > maxY) maxY = hours;

            barGroups.add(
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: hours,
                    color: AppColors.primary,
                    width: rangeType == ReportRangeType.month ? 6 : 16, // Thinner for month
                    borderRadius: BorderRadius.circular(4),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: (maxY < 8 ? 8 : maxY * 1.2), // Dynamic max or at least 8h
                      color: AppColors.background.withOpacity(0.5),
                    )
                  ),
                ],
              )
            );
         }

         return Container(
            height: 300,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Enfoque (${_getRangeLabel(rangeType)})", style: const TextStyle(color: Colors.white, fontSize: 16)),
                const SizedBox(height: 24),
                Expanded(
                  child: BarChart(
                    BarChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index >= 0 && index < daysCount) {
                                if (index % labelStride != 0) return const SizedBox.shrink();
                                
                                final day = start.add(Duration(days: index));
                                String text = "";
                                if (rangeType == ReportRangeType.week) {
                                  const weekdays = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
                                  text = weekdays[day.weekday - 1];
                                } else {
                                  text = "${day.day}/${day.month}";
                                }
                                
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    text,
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)
                                  ),
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: barGroups,
                    ),
                  ),
                ),
              ],
            ),
         );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildMonthlyChart(Map<DateTime, double> dailyData) {
    // Aggregate by Month
    final Map<int, double> monthlyData = {};
    for (var entry in dailyData.entries) {
      final month = entry.key.month;
      monthlyData[month] = (monthlyData[month] ?? 0) + entry.value;
    }

    final List<BarChartGroupData> barGroups = [];
    double maxY = 0;

    for (int i = 1; i <= 12; i++) {
       final seconds = monthlyData[i] ?? 0;
       final hours = seconds / 3600;
       if (hours > maxY) maxY = hours;

       barGroups.add(
         BarChartGroupData(
           x: i,
           barRods: [
             BarChartRodData(
               toY: hours,
               color: AppColors.primary,
               width: 12,
               borderRadius: BorderRadius.circular(4),
               backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: (maxY < 10 ? 10 : maxY * 1.2),
                      color: AppColors.background.withOpacity(0.5),
                )
             )
           ]
         )
       );
    }

    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface,borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           const Text("Enfoque Mensual (Año Actual)", style: TextStyle(color: Colors.white, fontSize: 16)),
           const SizedBox(height: 24),
           Expanded(
             child: BarChart(
               BarChartData(
                 gridData: const FlGridData(show: false),
                 titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 1 && index <= 12) {
                            const months = ['E', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(months[index - 1], style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                            );
                          }
                          return const SizedBox.shrink();
                        }
                      )
                    )
                 ),
                 borderData: FlBorderData(show: false),
                 barGroups: barGroups,
               ),
             ),
           )
        ],
      )
    );
  }

  String _getRangeLabel(ReportRangeType type) {
    switch (type) {
      case ReportRangeType.week: return "Últimos 7 días";
      case ReportRangeType.month: return "Últimos 30 días";
      case ReportRangeType.year: return "Último año";
    }
  }
}

class _PillarDistributionChart extends ConsumerWidget {
  final List<Pillar> pillars;
  
  const _PillarDistributionChart({required this.pillars});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use provider for range
    final asyncData = ref.watch(pillarDistributionProvider);

    return asyncData.when(
      data: (data) {
        if (data.values.every((v) => v == 0)) {
           return Container(
             height: 200,
             alignment: Alignment.center,
             decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
             child: const Text("Sin datos registrados", style: TextStyle(color: AppColors.textSecondary)),
           );
        }

        final totalSeconds = data.values.fold(0.0, (sum, val) => sum + val);

        final List<PieChartSectionData> sections = [];
        
        // Map data to pillars to get colors
        for (var entry in data.entries) {
           if (entry.value <= 0) continue;
           
           final pillar = pillars.firstWhere(
             (p) => p.id == entry.key, 
             orElse: () => Pillar(id: 'unknown', workspaceId: '', nombre: 'Otro', code: 'OTHER', colorHex: '#888888', icono: 'help', orden: 0, activo: true, creadoEn: DateTime.now(), actualizadoEn: DateTime.now())
           );
           
           Color color = Colors.grey;
           try {
             color = Color(int.parse(pillar.colorHex.replaceFirst('#', '0xFF')));
           } catch (_) {}

           final percentage = (entry.value / totalSeconds * 100);
           
           sections.add(
             PieChartSectionData(
               color: color,
               value: entry.value,
               title: '${percentage.round()}%',
               radius: 50,
               titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
               badgeWidget: _Badge(
                 icon: pillar.icono, 
                 size: 30, 
                 borderColor: color
               ),
               badgePositionPercentageOffset: .98,
             )
           );
        }

        return Container(
           height: 300,
           padding: const EdgeInsets.all(16),
           decoration: BoxDecoration(
             color: AppColors.surface,
             borderRadius: BorderRadius.circular(16),
           ),
           child: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               const Text("Distribución por Categoría", style: TextStyle(color: Colors.white, fontSize: 16)),
               const SizedBox(height: 24),
               Expanded(
                 child: PieChart(
                   PieChartData(
                     sectionsSpace: 4,
                     centerSpaceRadius: 40,
                     sections: sections,
                   ),
                 ),
               ),
             ],
           ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox(),
    );
  }
}

class _DetailedTimeList extends ConsumerWidget {
  const _DetailedTimeList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(taskDurationsProvider);
    
    return asyncData.when(
      data: (items) {
         if (items.isEmpty) {
           return Container(
             width: double.infinity,
             padding: const EdgeInsets.all(16),
             decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
             child: const Text("No hay suficiente datos para el detalle", style: TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
           );
         }

         // Group by Pillar
         final Map<String, List<Map<String, dynamic>>> grouped = {};
         for (var item in items) {
            final pillar = item['pillar_name'] as String;
            if (!grouped.containsKey(pillar)) grouped[pillar] = [];
            grouped[pillar]!.add(item);
         }

         // Find overall max duration
         final double maxDuration = items.fold(0.0, (max, item) {
            final val = (item['total_seconds'] as int).toDouble();
            return val > max ? val : max;
         });

         return Container(
           padding: const EdgeInsets.all(16),
           decoration: BoxDecoration(
             color: AppColors.surface,
             borderRadius: BorderRadius.circular(16),
           ),
           child: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               const Text("Detalle por Categoría y Track", style: TextStyle(color: Colors.white, fontSize: 16)),
               const SizedBox(height: 16),
               
               ...grouped.entries.map((entry) {
                 final pillarName = entry.key;
                 final pillarItems = entry.value;
                 // Get color from first item
                 String colorHex = pillarItems.first['pillar_color'];
                 Color pColor = AppColors.primary;
                 try { pColor = Color(int.parse(colorHex.replaceFirst('#', '0xFF'))); } catch (_) {}

                 return Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Padding(
                       padding: const EdgeInsets.only(top: 12.0, bottom: 8.0),
                       child: Row(
                         children: [
                           Icon(Icons.label, color: pColor, size: 16),
                           const SizedBox(width: 8),
                           Text(pillarName, style: TextStyle(color: pColor, fontWeight: FontWeight.bold, fontSize: 14)),
                         ],
                       ),
                     ),
                     ...pillarItems.map((item) {
                       final String title = item['task_title'];
                       final int seconds = item['total_seconds'];
                       
                       final double activeRatio = maxDuration > 0 ? seconds / maxDuration : 0;
                       
                       // Formatting update: if > 24h, show days?
                       final durationStr = _formatDuration(seconds);

                       return Padding(
                         padding: const EdgeInsets.symmetric(vertical: 4.0),
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Row(
                               children: [
                                 Expanded(
                                   child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 13))
                                 ),
                                 Text(durationStr, style: const TextStyle(color: Colors.white70, fontFamily: 'Monospace', fontSize: 12)),
                               ],
                             ),
                             const SizedBox(height: 4),
                             Container(
                               height: 6,
                               width: double.infinity,
                               decoration: BoxDecoration(
                                 color: AppColors.background,
                                 borderRadius: BorderRadius.circular(3),
                               ),
                               alignment: Alignment.centerLeft,
                               child: FractionallySizedBox(
                                 widthFactor: activeRatio,
                                 child: Container(
                                   decoration: BoxDecoration(
                                     color: pColor.withOpacity(0.8),
                                     borderRadius: BorderRadius.circular(3),
                                   ),
                                 ),
                               ),
                             )
                           ],
                         ),
                       );
                     }),
                     const Divider(color: AppColors.background, height: 24),
                   ],
                 );
               }),
             ],
           ),
         );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
    );
  }

  String _formatDuration(int totalSeconds) {
    if (totalSeconds < 60) return "${totalSeconds}s";
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    if (h > 0) return "${h}h ${m}m";
    return "${m}m";
  }
}

class _Badge extends StatelessWidget {
  final String icon;
  final double size;
  final Color borderColor;

  const _Badge({required this.icon, required this.size, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    IconData iconData = Icons.category;
    switch (icon) {
      case 'work': iconData = Icons.work; break;
      case 'code': iconData = Icons.terminal; break;
      case 'school': iconData = Icons.school; break;
      case 'health': iconData = Icons.favorite; break;
      case 'fitness': iconData = Icons.fitness_center; break;
      case 'home': iconData = Icons.home; break;
      case 'kitchen': iconData = Icons.restaurant; break;
      case 'games': iconData = Icons.sports_esports; break;
      case 'pets': iconData = Icons.pets; break;
      case 'movie': iconData = Icons.movie; break;
      case 'tv': iconData = Icons.tv; break;
      case 'music': iconData = Icons.music_note; break;
      case 'art': iconData = Icons.palette; break;
      case 'social': iconData = Icons.people; break;
      case 'travel': iconData = Icons.flight; break;
      case 'money': iconData = Icons.attach_money; break;
      
      // New Icons
      case 'walk': iconData = Icons.directions_walk; break;
      case 'bed': iconData = Icons.bed; break; // Flutter 2.5+
      case 'rest': iconData = Icons.weekend; break;
      case 'car': iconData = Icons.directions_car; break;
      case 'bike': iconData = Icons.two_wheeler; break;
      case 'therapy': iconData = Icons.self_improvement; break;
      
      default: iconData = Icons.category;
    }

    return AnimatedContainer(
      duration: PieChart.defaultDuration,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            offset: const Offset(3, 3),
            blurRadius: 3,
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.15),
      child: Center(child: Icon(iconData, color: borderColor, size: size * 0.6)),
    );
  }
}
