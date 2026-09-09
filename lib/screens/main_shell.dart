import 'package:flutter/material.dart';
import 'package:psc_update_service/psc_update_service.dart';
import '../theme/app_theme.dart';
import '../widgets/floating_nav_bar.dart';
import 'notes/notes_screen.dart';
import 'notes/note_editor_screen.dart';
import 'labels/labels_screen.dart';
import 'search/search_screen.dart';
import 'settings/settings_screen.dart';
import '../widgets/notification_center.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // A MainShell can be rebuilt if the user returns to the home route. Keep the
  // update prompt tied to the app session instead of navigation events.
  static bool _hasCheckedForUpdateThisSession = false;
  int _index = 0;

  late final List<Widget> _pages;

  final _navItems = const [
    NavBarItem(icon: Icons.sticky_note_2_rounded, label: 'Notes'),
    NavBarItem(icon: Icons.label_rounded, label: 'Labels'),
    NavBarItem(icon: Icons.search_rounded, label: 'Search'),
    NavBarItem(icon: Icons.settings_rounded, label: 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    _pages = [
      NotesScreen(onOpenNotifications: _openNotifications),
      const LabelsScreen(),
      const SearchScreen(),
      const SettingsScreen(),
    ];

    // The first MainShell is the initial home screen shown after app launch.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_hasCheckedForUpdateThisSession || !mounted || _index != 0) return;
      _hasCheckedForUpdateThisSession = true;

      try {
        await PscUpdateService.checkAndPromptIfNeeded(
          context,
          appKey: 'psc_notes',
          appName: 'PSC Notes',
        );
      } catch (e, stackTrace) {
        debugPrint('PSC Update Check Failed: $e');
        debugPrint('$stackTrace');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final showFab = _index == 0 || _index == 1; // Notes & Labels tabs only

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: KeyedSubtree(
          key: ValueKey<int>(_index),
          child: _pages[_index],
        ),
      ),
      floatingActionButton: showFab
          ? AnimatedScale(
              scale: 1.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: glowShadow(AppColors.primary, opacity: 0.35),
                ),
                child: FloatingActionButton(
                  elevation: 0,
                  focusElevation: 0,
                  hoverElevation: 0,
                  highlightElevation: 0,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  onPressed: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => const NoteEditorScreen(),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 1),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            )),
                            child: child,
                          );
                        },
                        transitionDuration: const Duration(milliseconds: 320),
                      ),
                    );
                  },
                  child: const Icon(Icons.add_rounded, size: 30),
                ),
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

  void _openNotifications() {
    final notifications = <String>[]; // Replace with real notifications when available

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NotificationCenter(notifications: notifications),
    );
  }
}
