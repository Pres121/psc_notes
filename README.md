# PSC Notes

A dark, green-accented notepad app — matches the look of PSC Calculator and
PSC Calendar.

## Features

- **Notes tab** — pinned notes grouped at the top, everything else below
- **Labels tab** — Personal / Work / Ideas / Important, each color-coded,
  tap a label to see just those notes
- **Search tab** — find notes by title or content
- **Settings tab** — pin-grouping preference, clear all notes, about
- **Note editor** — big distraction-free title + body, tap the label chip
  to change it, pin/unpin and delete from the app bar
- Notes save automatically when you leave the editor — empty notes are
  discarded rather than cluttering your list
- Floating "+" button to start a new note from the Notes or Labels tab

## Setup

1. **Install Flutter**: https://docs.flutter.dev/get-started/install
2. Unzip this project and open a terminal in the project folder.
3. Generate platform folders for your machine:
   ```bash
   flutter create .
   ```
4. Install dependencies:
   ```bash
   flutter pub get
   ```
5. Run it:
   ```bash
   flutter run
   ```

## Notes on data

Notes currently live **in memory only** and reset each time the app
restarts — it starts with a few example notes seeded so it isn't empty.
The save-on-exit behavior in the editor relies on the in-app back arrow;
a hardware/gesture back on Android bypasses that handler, so if you want
rock-solid save-on-every-exit plus notes that persist between launches,
the next step is wiring in `shared_preferences` (simple) or a local
database like `sqflite`/`isar` (more capable), both through
`lib/data/note_store.dart`. Happy to add either if you'd like.

## Project structure

```
lib/
├── main.dart                          # Boots the app, provides NoteStore
├── theme/
│   └── app_theme.dart                  # Same dark/green theme as the other PSC apps
├── models/
│   └── note.dart                       # Note model + NoteLabel (color, icon, name)
├── data/
│   └── note_store.dart                 # In-memory store + InheritedNotifier provider
├── widgets/
│   ├── floating_nav_bar.dart           # Bottom nav bar
│   └── note_card.dart                  # Shared note row + empty state
└── screens/
    ├── main_shell.dart                 # Bottom nav + floating add button
    ├── notes/
    │   ├── notes_screen.dart           # Pinned + other notes
    │   └── note_editor_screen.dart     # Create/edit a note
    ├── labels/
    │   ├── labels_screen.dart          # Label overview grid with counts
    │   └── label_notes_screen.dart     # Notes filtered by one label
    ├── search/
    │   └── search_screen.dart          # Search by title/content
    └── settings/
        └── settings_screen.dart        # Preferences, clear data, about
```
