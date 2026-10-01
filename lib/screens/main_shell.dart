import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:psc_update_service/psc_update_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/notification_center.dart';
import 'labels/labels_screen.dart';
import 'notes/note_editor_screen.dart';
import 'notes/notes_screen.dart';
import 'search/search_screen.dart';
import 'settings/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  static const String _baseUrl = 'https://psc-version-control.onrender.com';
  static const String _dismissedAnnouncementsKey =
      'psc_notes_dismissed_announcement_ids';

  int _index = 0;
  List<AppNotification> _notifications = const [];
  final Set<String> _dismissedAnnouncementIds = <String>{};
  late final Future<void> _dismissedAnnouncementsLoaded;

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
    _dismissedAnnouncementsLoaded = _loadDismissedAnnouncementIds();
    WidgetsBinding.instance.addObserver(this);

    _pages = [
      NotesScreen(
        onOpenNotifications: _openNotifications,
        notificationCount: _notifications.length,
      ),
      const LabelsScreen(),
      const SearchScreen(),
      const SettingsScreen(),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _index != 0) return;
      await _refreshNotifications(showUpdateDialogIfNeeded: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshNotifications(showUpdateDialogIfNeeded: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showFab = _index == 0 || _index == 1;

    _pages[0] = NotesScreen(
      onOpenNotifications: _openNotifications,
      notificationCount: _notifications.length,
    );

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
                            ).animate(
                              CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutCubic,
                              ),
                            ),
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NotificationCenter(
        notifications: _notifications,
        onDeleteNotification: _removeNotification,
      ),
    );
  }

  void _removeNotification(AppNotification notification) {
    if (!mounted) return;
    setState(() {
      _notifications = _notifications
          .where((item) => item.id != notification.id)
          .toList(growable: false);
    });

    if (notification.persistDismissal) {
      _dismissAnnouncement(notification.id);
    }
  }

  Future<void> _refreshNotifications({
    required bool showUpdateDialogIfNeeded,
  }) async {
    try {
      final shouldCheckUpdate = showUpdateDialogIfNeeded;

      PscUpdateInfo? updateInfo;
      if (shouldCheckUpdate) {
        updateInfo = await PscUpdateService.checkForUpdate(appKey: 'psc_notes');
      }

      await _dismissedAnnouncementsLoaded;
      final announcementNotification = await _fetchAnnouncementNotification();
      if (!mounted) return;

      setState(() {
        _notifications = [
          if (updateInfo != null) ..._notificationsFromUpdateInfo(updateInfo),
          if (announcementNotification != null) announcementNotification,
        ];
      });

      if (shouldCheckUpdate && updateInfo != null && mounted) {
        await showPscUpdateDialog(
          context,
          appName: 'PSC Notes',
          info: updateInfo,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('PSC Update/Announcement Check Failed: $e');
      debugPrint('$stackTrace');
    }
  }

  List<AppNotification> _notificationsFromUpdateInfo(PscUpdateInfo info) {
    if (!info.updateAvailable && !info.updateRequired) {
      return const [];
    }

    final title = (info.title ?? '').trim();
    final message = (info.message ?? '').trim();
    final versionLabel = (info.latestVersion ?? '').trim();
    final releaseNotes = info.releaseNotes
        .where((note) => note.trim().isNotEmpty)
        .map((note) => '• ${note.trim()}')
        .toList();

    final summary = info.updateRequired
        ? 'Update required'
        : 'New version available';
    final fullTitle = title.isNotEmpty ? '$summary - $title' : summary;

    return [
      AppNotification(
        id:
            'update_${info.latestBuild ?? 0}_${versionLabel.isEmpty ? 'unknown' : versionLabel}',
        title: versionLabel.isNotEmpty ? '$fullTitle ($versionLabel)' : fullTitle,
        message: _buildUpdateMessage(message, releaseNotes),
      ),
    ];
  }

  String _buildUpdateMessage(String message, List<String> releaseNotes) {
    final content = <String>[];
    if (message.isNotEmpty) {
      content.add(message);
    }
    if (releaseNotes.isNotEmpty) {
      content.add(releaseNotes.join('\n'));
    }
    return content.join('\n\n');
  }

  Future<AppNotification?> _fetchAnnouncementNotification() async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/v1/announcements/check'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(<String, String>{'app_key': 'psc_notes'}),
      );

      if (response.statusCode != 200) {
        return null;
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      if (payload['has_announcement'] != true) {
        return null;
      }

      final announcement = payload['announcement'] as Map<String, dynamic>?;
      if (announcement == null) {
        return null;
      }

      final id = (announcement['id'] as String? ?? '').trim();
      final title = (announcement['title'] as String? ?? 'Announcement').trim();
      final message = (announcement['message'] as String? ?? '').trim();

      final fallbackId = '${title.toLowerCase()}::${message.toLowerCase()}';
      final stableId = id.isNotEmpty ? id : fallbackId;

      if (_dismissedAnnouncementIds.contains(stableId)) {
        return null;
      }

      return AppNotification(
        id: stableId,
        title: title,
        message: message,
        persistDismissal: true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadDismissedAnnouncementIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids =
          prefs.getStringList(_dismissedAnnouncementsKey) ?? const <String>[];
      _dismissedAnnouncementIds
        ..clear()
        ..addAll(ids);
    } catch (_) {
      _dismissedAnnouncementIds.clear();
    }
  }

  Future<void> _dismissAnnouncement(String announcementId) async {
    _dismissedAnnouncementIds.add(announcementId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _dismissedAnnouncementsKey,
        _dismissedAnnouncementIds.toList(growable: false),
      );
    } catch (_) {
      // Keep in-memory dismissal even if disk persistence fails.
    }
  }
}
