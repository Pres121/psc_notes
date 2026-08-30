import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/note_store.dart';
import '../../widgets/note_card.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/psclogo.png',
                  height: 28,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 10),
                Text('Notes', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                Text(
                  '${notes.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const EmptyState(
                    icon: Icons.sticky_note_2_rounded,
                    message: 'No notes yet.\nTap + to write your first one.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                    children: [
                      if (pinned.isNotEmpty) ...[
                        const _SectionLabel('Pinned'),
                        const SizedBox(height: 10),
                        ...pinned.map(
                          (note) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: NoteCard(
                              note: note,
                              onTap: () => _openEditor(context, note.id),
                              onTogglePin: () => store.togglePin(note.id),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (others.isNotEmpty) ...[
                        _SectionLabel(pinned.isEmpty ? 'All notes' : 'Others'),
                        const SizedBox(height: 10),
                        ...others.map(
                          (note) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: NoteCard(
                              note: note,
                              onTap: () => _openEditor(context, note.id),
                              onTogglePin: () => store.togglePin(note.id),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _openEditor(BuildContext context, String noteId) {
    final store = NoteProvider.of(context);
    final note = store.all.firstWhere((n) => n.id == noteId);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => NoteEditorScreen(existing: note)),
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
      style: Theme.of(context)
          .textTheme
          .labelLarge
          ?.copyWith(color: AppColors.textMuted),
    );
  }
}
