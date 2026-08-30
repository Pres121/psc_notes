import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/floating_nav_bar.dart';
import 'notes/notes_screen.dart';
import 'notes/note_editor_screen.dart';
import 'labels/labels_screen.dart';
import 'search/search_screen.dart';
import 'settings/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    NotesScreen(),
    LabelsScreen(),
    SearchScreen(),
    SettingsScreen(),
  ];

  final _navItems = const [
    NavBarItem(icon: Icons.sticky_note_2_rounded, label: 'Notes'),
    NavBarItem(icon: Icons.label_rounded, label: 'Labels'),
    NavBarItem(icon: Icons.search_rounded, label: 'Search'),
    NavBarItem(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final showFab = _index == 0 || _index == 1; // Notes & Labels only

    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButton: showFab
          ? Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: glowShadow(AppColors.primary, opacity: 0.4),
              ),
              child: FloatingActionButton(
                backgroundColor: AppColors.primary,
                foregroundColor: const Color(0xFF06170D),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NoteEditorScreen(),
                    ),
                  );
                },
                child: const Icon(Icons.add_rounded, size: 28),
              ),
            )
          : null,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _index,
        items: _navItems,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
