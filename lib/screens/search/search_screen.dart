import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/note_store.dart';
import '../../widgets/note_card.dart';
import '../notes/note_editor_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = NoteProvider.of(context);
    final results = store.search(_query);

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Text('Search', style: Theme.of(context).textTheme.headlineMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: TextField(
              controller: _controller,
              onChanged: (v) => setState(() => _query = v),
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Search notes…',
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textMuted),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: AppColors.textMuted),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: _query.isEmpty
                ? const EmptyState(
                    icon: Icons.travel_explore_rounded,
                    message: 'Start typing to search your notes.',
                  )
                : results.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_rounded,
                        message: 'No notes match your search.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final note = results[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: NoteCard(
                              note: note,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      NoteEditorScreen(existing: note),
                                ),
                              ),
                              onTogglePin: () => store.togglePin(note.id),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
