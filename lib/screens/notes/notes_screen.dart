import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/note_store.dart';
import '../../models/note.dart';
import '../../widgets/note_card.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatefulWidget {
  final VoidCallback? onOpenNotifications;
  final int notificationCount;

  const NotesScreen({
    super.key,
    this.onOpenNotifications,
    this.notificationCount = 0,
  });

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  @override
  Widget build(BuildContext context) {
    final store = NoteProvider.of(context);
    final notes = store.sorted;
    final pinned = notes.where((n) => n.pinned).toList();
    final others = notes.where((n) => !n.pinned).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // Header Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary, width: 1.2),
                    boxShadow: glowShadow(AppColors.primary, opacity: 0.25),
                  ),
                  child: Image.asset(
                    'assets/images/psclogo.png',
                    height: 22,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    store.displayName.isNotEmpty
                        ? store.displayName
                        : 'PSC Notes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ) ??
                        const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                  ),
                ),
                if (widget.onOpenNotifications != null) ...[
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: widget.onOpenNotifications,
                        tooltip: 'Notifications',
                        splashRadius: 20,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.textPrimary,
                          size: 22,
                        ),
                      ),
                      if (widget.notificationCount > 0)
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: AppColors.background, width: 1.5),
                            ),
                            child: Text(
                              widget.notificationCount > 99 ? '99+' : '${widget.notificationCount}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.sticky_note_2_rounded,
                        size: 14,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${notes.length} ${notes.length == 1 ? "note" : "notes"}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Notes List with Staggered Entrance & Swipe Actions
          Expanded(
            child: notes.isEmpty
                ? const EmptyState(
                    icon: Icons.sticky_note_2_rounded,
                    message: 'No notes yet.\nTap + to create your first note.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    children: [
                      if (pinned.isNotEmpty) ...[
                        const _SectionLabel('Pinned Notes'),
                        const SizedBox(height: 10),
                        ...pinned.asMap().entries.map((entry) {
                          final index = entry.key;
                          final note = entry.value;
                          return _AnimatedDismissibleCard(
                            key: ValueKey('pinned_${note.id}'),
                            note: note,
                            index: index,
                            onTap: () => _openEditor(context, note),
                            onTogglePin: () => store.togglePin(note.id),
                            onDismissed: () => _deleteNoteWithUndo(context, store, note),
                          );
                        }),
                        const SizedBox(height: 16),
                      ],
                      if (others.isNotEmpty) ...[
                        _SectionLabel(pinned.isEmpty ? 'All Notes' : 'Other Notes'),
                        const SizedBox(height: 10),
                        ...others.asMap().entries.map((entry) {
                          final index = entry.key + (pinned.length);
                          final note = entry.value;
                          return _AnimatedDismissibleCard(
                            key: ValueKey('other_${note.id}'),
                            note: note,
                            index: index,
                            onTap: () => _openEditor(context, note),
                            onTogglePin: () => store.togglePin(note.id),
                            onDismissed: () => _deleteNoteWithUndo(context, store, note),
                          );
                        }),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _openEditor(BuildContext context, Note note) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => NoteEditorScreen(existing: note),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slideIn = Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

          final fadeIn = FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: child,
          );

          return SlideTransition(position: slideIn, child: fadeIn);
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    );
  }

  void _deleteNoteWithUndo(
      BuildContext context, NoteStore store, Note note) {
    store.deleteNote(note.id);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${note.title.isEmpty ? "Untitled Note" : note.title}"'),
        backgroundColor: AppColors.textPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppColors.primary,
          onPressed: () {
            store.addNote(note);
          },
        ),
      ),
    );
  }
}

/// Helper card wrapper handling staggered animation + swipe-to-delete.
class _AnimatedDismissibleCard extends StatelessWidget {
  final Note note;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDismissed;

  const _AnimatedDismissibleCard({
    super.key,
    required this.note,
    required this.index,
    required this.onTap,
    required this.onTogglePin,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final delay = (index * 40).clamp(0, 300);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Dismissible(
          key: ValueKey('dismiss_${note.id}'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => onDismissed(),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Delete',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
              ],
            ),
          ),
          child: NoteCard(
            note: note,
            onTap: onTap,
            onTogglePin: onTogglePin,
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
    );
  }
}
