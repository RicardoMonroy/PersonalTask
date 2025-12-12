import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'personal_task.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS task_steps (
          id TEXT PRIMARY KEY,
          task_id TEXT NOT NULL,
          title TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL,
          FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE
        )
      ''');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_task_steps_task ON task_steps(task_id)');
    }
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Planes y límites
    await db.execute('''
      CREATE TABLE plans (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        level INTEGER NOT NULL,
        monthly_price REAL,
        yearly_price REAL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE plan_limits (
        id TEXT PRIMARY KEY,
        plan_id TEXT NOT NULL,
        max_pillars INTEGER,
        max_active_tasks INTEGER,
        max_workspaces_per_user INTEGER,
        max_members_per_workspace INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES plans (id) ON DELETE CASCADE
      )
    ''');

    // 2. Usuarios y workspaces
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        full_name TEXT,
        avatar_url TEXT,
        created_at TEXT NOT NULL,
        last_login_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE workspaces (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        owner_id TEXT NOT NULL,
        plan_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (owner_id) REFERENCES users (id) ON DELETE RESTRICT,
        FOREIGN KEY (plan_id) REFERENCES plans (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE workspace_users (
        id TEXT PRIMARY KEY,
        workspace_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        role TEXT NOT NULL,
        invitation_status TEXT NOT NULL DEFAULT 'accepted',
        created_at TEXT NOT NULL,
        UNIQUE (workspace_id, user_id),
        FOREIGN KEY (workspace_id) REFERENCES workspaces (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE subscriptions (
        id TEXT PRIMARY KEY,
        workspace_id TEXT NOT NULL,
        plan_id TEXT NOT NULL,
        status TEXT NOT NULL,
        started_at TEXT NOT NULL,
        ends_at TEXT,
        renews_at TEXT,
        provider TEXT,
        provider_ref TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (workspace_id) REFERENCES workspaces (id) ON DELETE CASCADE,
        FOREIGN KEY (plan_id) REFERENCES plans (id)
      )
    ''');

    // 3. Entidades de negocio
    await db.execute('''
      CREATE TABLE pillars (
        id TEXT PRIMARY KEY,
        workspace_id TEXT NOT NULL,
        name TEXT NOT NULL,
        code TEXT NOT NULL,
        color_hex TEXT NOT NULL,
        icon_name TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (workspace_id) REFERENCES workspaces (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_pillars_workspace ON pillars(workspace_id)');

    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        workspace_id TEXT NOT NULL,
        pillar_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        status TEXT NOT NULL DEFAULT 'pending',
        priority TEXT NOT NULL DEFAULT 'medium',
        due_date TEXT,
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (workspace_id) REFERENCES workspaces (id) ON DELETE CASCADE,
        FOREIGN KEY (pillar_id) REFERENCES pillars (id) ON DELETE RESTRICT
      )
    ''');
    await db.execute('CREATE INDEX idx_tasks_workspace ON tasks(workspace_id)');
    await db.execute('CREATE INDEX idx_tasks_pillar ON tasks(pillar_id)');
    await db.execute('CREATE INDEX idx_tasks_status ON tasks(status)');

    await db.execute('''
      CREATE TABLE task_steps (
        id TEXT PRIMARY KEY,
        task_id TEXT NOT NULL,
        title TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_task_steps_task ON task_steps(task_id)');

    await db.execute('''
      CREATE TABLE time_entries (
        id TEXT PRIMARY KEY,
        workspace_id TEXT NOT NULL,
        task_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        started_at TEXT NOT NULL,
        ended_at TEXT,
        duration_seconds INTEGER,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (workspace_id) REFERENCES workspaces (id) ON DELETE CASCADE,
        FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_time_entries_workspace ON time_entries(workspace_id)');
    await db.execute('CREATE INDEX idx_time_entries_task ON time_entries(task_id)');
    await db.execute('CREATE INDEX idx_time_entries_user ON time_entries(user_id)');
    await db.execute('CREATE INDEX idx_time_entries_started ON time_entries(started_at)');

    // 4. Ajustes de usuario
    await db.execute('''
      CREATE TABLE user_settings (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        workspace_id TEXT,
        theme TEXT NOT NULL DEFAULT 'system',
        use_24h_format INTEGER NOT NULL DEFAULT 1,
        timezone TEXT NOT NULL DEFAULT 'UTC',
        daily_goal_minutes INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_user_settings_user ON user_settings(user_id)');
    
    // Seed data (Optional: Create initial Free plan)
    await db.execute('''
      INSERT INTO plans (id, name, type, level, monthly_price, yearly_price, created_at)
      VALUES 
      ('plan_free', 'Free', 'free', 0, 0, 0, '${DateTime.now().toIso8601String()}'),
      ('plan_personal', 'Personal', 'paid', 1, 4.99, 49.99, '${DateTime.now().toIso8601String()}')
    ''');
    
    await db.execute('''
      INSERT INTO plan_limits (id, plan_id, max_pillars, max_active_tasks, max_workspaces_per_user, max_members_per_workspace, created_at)
      VALUES 
      ('limit_free', 'plan_free', 3, 20, 1, 1, '${DateTime.now().toIso8601String()}'),
      ('limit_personal', 'plan_personal', 9999, 9999, 5, 1, '${DateTime.now().toIso8601String()}')
    ''');
  }
}
