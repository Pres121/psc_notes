import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'data/note_store.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(const PscNotesApp());
}

class PscNotesApp extends StatefulWidget {
  const PscNotesApp({super.key});

  @override
  State<PscNotesApp> createState() => _PscNotesAppState();
}

class _PscNotesAppState extends State<PscNotesApp> {
  final _store = NoteStore();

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
        theme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const MainShell(),
      ),
    );
  }
}
