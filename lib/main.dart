import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'database/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  // Asegura que los bindings de Flutter estén inicializados antes de ejecutar código nativo (como SQLite)
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Verificamos que NO estemos en la web para que dart:io (Platform) no falle.
  // 2. Si estamos en escritorio (Windows/Mac/Linux), inicializamos FFI.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // ENCIENDE LA DB Y LOS SEEDERS
  final dbHelper = DatabaseHelper();
  await dbHelper.seedDatabase();

  runApp(const UnicoAdminApp());
}

class UnicoAdminApp extends StatelessWidget {
  const UnicoAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema UnicoAdmin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF008060),
          primary: const Color(0xFF008060),
          secondary: const Color(0xFF2196F3),
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}