import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'database/database_helper.dart';
import 'views/dashboard_page.dart';
import 'package:provider/provider.dart';
import 'viewmodels/subject_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Konfigurasi SQLite berdasarkan platform
  if (kIsWeb) {
    // Chrome dan Edge
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux) {
    // Windows dan Linux
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Membuka database
  final db = await DatabaseHelper.instance.database;

  final tables = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type='table'",
  );

  debugPrint('Database berhasil dibuka!');
  debugPrint('Daftar tabel: $tables');

    runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SubjectViewModel()..loadSubjects(),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskViewModel()..loadTasks(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudyTask',
      theme: ThemeData(
        primaryColor: const Color(0xFF8064D8),
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        useMaterial3: true,
      ),
      home: const DashboardPage(),
    );
  }
}