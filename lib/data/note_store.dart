import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';

/// Holds all notes in memory and persists them to Hive local storage.
/// Users start completely fresh with zero default data on first install.
class NoteStore extends ChangeNotifier {
  static const String boxName = 'psc_notes_box';
  Box<dynamic>? _box;
  final List<Note> _notes = [];
  String _displayName = '';
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  String get displayName => _displayName;

  NoteStore() {
    _initHive();
  }

  Future<void> _initHive() async {
    try {
      if (Hive.isBoxOpen(boxName)) {
        _box = Hive.box<dynamic>(boxName);
      } else {
        _box = await Hive.openBox<dynamic>(boxName);
      }
      _loadFromBox();
    } catch (e) {
      debugPrint('Error initializing Hive box: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  void _loadFromBox() {
    _notes.clear();
    if (_box != null) {
      final nameVal = _box!.get('settings_display_name');
      if (nameVal is String) {
        _displayName = nameVal;
      }

      for (var key in _box!.keys) {
        if (key == 'settings_display_name') continue;
        final value = _box!.get(key);
        if (value is Map) {
          try {
            _notes.add(Note.fromMap(value));
          } catch (e) {
            debugPrint('Error parsing note from Hive: $e');
          }
        }
      }
    }
  }

  void updateDisplayName(String newName) {
    _displayName = newName.trim();
    _box?.put('settings_display_name', _displayName);
    notifyListeners();
  }

  void _saveNoteToBox(Note note) {
    _box?.put(note.id, note.toMap());
  }

  void _deleteNoteFromBox(String id) {
    _box?.delete(id);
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
    _saveNoteToBox(note);
    notifyListeners();
  }

  void updateNote(Note updated) {
    final index = _notes.indexWhere((n) => n.id == updated.id);
    if (index != -1) {
      _notes[index] = updated;
      _saveNoteToBox(updated);
      notifyListeners();
    }
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    _deleteNoteFromBox(id);
    notifyListeners();
  }

  void togglePin(String id) {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index].pinned = !_notes[index].pinned;
      _saveNoteToBox(_notes[index]);
      notifyListeners();
    }
  }

  String newId() => DateTime.now().millisecondsSinceEpoch.toString();
}

/// Makes a [NoteStore] available to the widget tree and rebuilds
/// dependents whenever it changes.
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
