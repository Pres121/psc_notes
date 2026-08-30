import 'package:flutter/material.dart';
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
      appBar: AppBar(
        title: Row(
          children: [
            Icon(label.icon, size: 18, color: label.color),
            const SizedBox(width: 8),
            Text(label.label),
          ],
        ),
      ),
      body: SafeArea(
        child: notes.isEmpty
            ? EmptyState(
                icon: Icons.label_off_rounded,
                message: 'No notes with the "${label.label}" label yet.',
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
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
