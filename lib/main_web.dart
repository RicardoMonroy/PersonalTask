import 'package:flutter/material.dart';

// Stub for web - SQLite is not supported on web
// The app will show appropriate UI messages when data is not available
void initializeDatabase() {
  debugPrint('Web platform detected - SQLite not available');
  // No-op for web - database operations will gracefully fail
}
