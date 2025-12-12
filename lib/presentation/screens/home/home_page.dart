import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/providers.dart';
import '../../app/app_colors.dart';
import 'views/focus_view.dart';
import 'views/pillars_view.dart';
import 'views/reports_view.dart';
import 'widgets/timer_bar.dart';
import '../../../../domain/entities/pillar.dart'; // For seeding
import 'package:uuid/uuid.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Seed initial data if empty
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _seedDataIfNeeded();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _seedDataIfNeeded() async {
    final pillars = await ref.read(tasksRepositoryProvider).getPillars('workspace_default'); 
    
    // Check if workspace exists, if not, create it (and user)
    // NOTE: This logic belongs in a specialized UseCase or Bootstrapper, but kept here for MVP speed.
    // In a real app, this happens on Authentication.
    
    if (pillars.isEmpty) {
      final dbHelper = ref.read(databaseHelperProvider);
      final db = await dbHelper.database;
      
      // Ensure User
      final userExists = await db.query('users', where: 'id = ?', whereArgs: ['user_default']);
      if (userExists.isEmpty) {
        await db.insert('users', {
          'id': 'user_default',
          'email': 'user@example.com',
          'full_name': 'Default User',
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      // Ensure Workspace
      final wsExists = await db.query('workspaces', where: 'id = ?', whereArgs: ['workspace_default']);
      if (wsExists.isEmpty) {
        await db.insert('workspaces', {
          'id': 'workspace_default',
          'name': 'My Workspace',
          'type': 'personal',
          'owner_id': 'user_default',
          'plan_id': 'plan_free', // From seeded plans
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      }

      final repo = ref.read(tasksRepositoryProvider);
      // Seeding with Codes as per design
      await repo.createPillar(Pillar(
        id: const Uuid().v4(),
        workspaceId: 'workspace_default',
        nombre: 'Estudio',
        code: 'STDY',
        colorHex: '#3B82F6', // Blue
        icono: 'school',
        orden: 0,
        activo: true,
        creadoEn: DateTime.now(),
        actualizadoEn: DateTime.now(),
      ));
      await repo.createPillar(Pillar(
        id: const Uuid().v4(),
        workspaceId: 'workspace_default',
        nombre: 'Ejercicio',
        code: 'FIT', 
        colorHex: '#4CAF50', // Green
        icono: 'health', // mapped to favorite/health
        orden: 1,
        activo: true,
        creadoEn: DateTime.now(),
        actualizadoEn: DateTime.now(),
      ));
       await repo.createPillar(Pillar(
        id: const Uuid().v4(),
        workspaceId: 'workspace_default',
        nombre: 'Proyectos',
        code: 'PROJ',
        colorHex: '#9C27B0', // Purple
        icono: 'work', // mapped to work
        orden: 2,
        activo: true,
        creadoEn: DateTime.now(),
        actualizadoEn: DateTime.now(),
      ));
      ref.invalidate(pillarsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 0, // Hide default toolbar, using custom TabBar below or in body
      ),
      body: Column(
        children: [
          // Custom Tab Bar
          Container(
            color: AppColors.background,
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: AppColors.surface,
              tabs: const [
                Tab(text: "FOCUS MODE"),
                Tab(text: "CATEGORÍAS"),
                Tab(text: "REPORTES"),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(), // Disable swipe to avoid conflict with lists
              children: const [
                FocusView(),
                PillarsView(),
                ReportsView(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
