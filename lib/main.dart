import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/app/app_widget.dart';

// Conditional import: use main_web.dart for web, main_desktop.dart for native
import 'main_web.dart' if (dart.library.io) 'main_desktop.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database (no-op on web, FFI on desktop)
  initializeDatabase();

  runApp(
    const ProviderScope(
      child: AppWidget(),
    ),
  );
}
