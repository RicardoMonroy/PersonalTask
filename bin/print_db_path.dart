import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';

void main() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  final path = await databaseFactory.getDatabasesPath();
  print('Database Path: $path/personal_task.db');
}
