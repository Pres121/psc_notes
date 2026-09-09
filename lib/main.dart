import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:psc_update_service/psc_update_service.dart';

import 'theme/app_theme.dart';
import 'data/note_store.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Initialize PSC Update Service
  // This connects the app to the central PSC version-control backend.
  PscUpdateService.configure(
    baseUrl: 'https://psc-version-control.onrender.com',
  );

  runApp(const PscNotesApp());
}

class PscNotesApp extends StatefulWidget {
  const PscNotesApp({super.key});

  @override
  State<PscNotesApp> createState() => _PscNotesAppState();
}

class _PscNotesAppState extends State<PscNotesApp> {
  late final NoteStore _store;

  @override
  void initState() {
    super.initState();
    _store = NoteStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NoteProvider(
      store: _store,
      child: MaterialApp(
        title: 'PSC Notes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}