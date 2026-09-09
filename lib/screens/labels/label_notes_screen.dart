import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/note_store.dart';
import '../../models/note.dart';
import '../../widgets/note_card.dart';
import '../notes/note_editor_screen.dart';

class LabelNotesScreen extends StatelessWidget {
  final NoteLabel label;

  const LabelNotesScreen({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final store = NoteProvider.of(context);
    final notes = store.forLabel(label);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: label.color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(label.icon, size: 16, color: label.color),
            ),
            const SizedBox(width: 10),
            Text(
              label.label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: notes.isEmpty
            ? EmptyState(
                icon: Icons.label_off_rounded,
                message: 'No notes under "${label.label}" yet.',
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: NoteCard(
                      note: note,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => NoteEditorScreen(existing: note),
                        ),
                      ),
                      onTogglePin: () => store.togglePin(note.id),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
