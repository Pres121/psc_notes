import 'package:flutter/material.dart';
import '../models/note.dart';

/// Holds all notes in memory and notifies listeners when they change.
/// Seeded with a few example notes so the app isn't empty on first run.
class NoteStore extends ChangeNotifier {
  final List<Note> _notes = [];
  int _nextId = 1;

  NoteStore() {
    _seedExamples();
  }

  List<Note> get all => List.unmodifiable(_notes);

  /// Pinned notes first, then everything else — both sorted by most
  /// recently updated.
  List<Note> get sorted {
    final list = List<Note>.from(_notes);
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  List<Note> forLabel(NoteLabel label) {
    final list = _notes.where((n) => n.label == label).toList();
    list.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  int countForLabel(NoteLabel label) =>
      _notes.where((n) => n.label == label).length;

  List<Note> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final matches = _notes.where((n) {
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return matches;
  }

  void addNote(Note note) {
    _notes.add(note);
    notifyListeners();
  }

  void updateNote(Note updated) {
    final index = _notes.indexWhere((n) => n.id == updated.id);
    if (index != -1) {
      _notes[index] = updated;
      notifyListeners();
    }
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  void togglePin(String id) {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index].pinned = !_notes[index].pinned;
      notifyListeners();
    }
  }

  String newId() => '${_nextId++}';

  void _seedExamples() {
    _notes.addAll([
      Note(
        id: newId(),
        title: 'Welcome to PSC Notes',
        content:
            'Tap the + button to add a new note. Tap any note to open '
            'and edit it. Long note titles and content are trimmed to a '
            'short preview in the list.',
        label: NoteLabel.ideas,
        pinned: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      Note(
        id: newId(),
        title: 'Grocery list',
        content: 'Milk, eggs, bread, coffee, spinach, chicken breast.',
        label: NoteLabel.personal,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Note(
        id: newId(),
        title: 'Q3 planning notes',
        content:
            'Follow up with the design team about the new onboarding '
            'flow. Review budget numbers before Friday\'s meeting.',
        label: NoteLabel.work,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Note(
        id: newId(),
        title: 'Renew car insurance',
        content: 'Policy expires end of month — call before the 28th.',
        label: NoteLabel.important,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ]);
  }
}

/// Makes a [NoteStore] available to the widget tree and rebuilds
/// dependents whenever it changes — a minimal stand-in for a state
/// management package.
class NoteProvider extends InheritedNotifier<NoteStore> {
  const NoteProvider({
    super.key,
    required NoteStore store,
    required super.child,
  }) : super(notifier: store);

  static NoteStore of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<NoteProvider>();
    assert(provider != null, 'No NoteProvider found in context');
    return provider!.notifier!;
  }
}
