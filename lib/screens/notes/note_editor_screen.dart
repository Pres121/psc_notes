import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../data/note_store.dart';
import '../../models/note.dart';

/// Create or edit a note. Pass [existing] to edit; leave null to create.
/// Saving happens automatically when leaving the screen via the back
/// button — empty notes are discarded rather than saved.
class NoteEditorScreen extends StatefulWidget {
  final Note? existing;

  const NoteEditorScreen({super.key, this.existing});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late NoteLabel _label;
  late bool _pinned;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final n = widget.existing;
    _titleController = TextEditingController(text: n?.title ?? '');
    _contentController = TextEditingController(text: n?.content ?? '');
    _label = n?.label ?? NoteLabel.personal;
    _pinned = n?.pinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _handleBack() {
    final store = NoteProvider.of(context);
    final title = _titleController.text;
    final content = _contentController.text;
    final isBlank = title.trim().isEmpty && content.trim().isEmpty;

    if (_isEditing) {
      if (isBlank) {
        store.deleteNote(widget.existing!.id);
      } else {
        store.updateNote(
          widget.existing!.copyWith(
            title: title,
            content: content,
            label: _label,
            pinned: _pinned,
            updatedAt: DateTime.now(),
          ),
        );
      }
    } else {
      if (!isBlank) {
        store.addNote(
          Note(
            id: store.newId(),
            title: title,
            content: content,
            label: _label,
            pinned: _pinned,
          ),
        );
      }
    }

    Navigator.of(context).pop();
  }

  void _delete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete note?'),
        content: const Text('This can\'t be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              NoteProvider.of(context).deleteNote(widget.existing!.id);
              Navigator.of(context).pop(); // close dialog
              Navigator.of(context).pop(); // close editor
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _pickLabel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Label', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                ...NoteLabel.values.map((label) {
                  final selected = label == _label;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() => _label = label);
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? label.color.withValues(alpha: 0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? label.color
                                  : AppColors.divider,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(label.icon, size: 18, color: label.color),
                              const SizedBox(width: 12),
                              Text(label.label,
                                  style:
                                      Theme.of(context).textTheme.bodyLarge),
                              const Spacer(),
                              if (selected)
                                Icon(Icons.check_rounded,
                                    size: 18, color: label.color),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final timestamp = widget.existing == null
        ? null
        : 'Edited ${DateFormat('MMM d, h:mm a').format(widget.existing!.updatedAt)}';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(_isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _pinned = !_pinned),
            icon: Icon(
              _pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              color: _pinned ? AppColors.primary : AppColors.textSecondary,
            ),
            tooltip: 'Pin',
          ),
          if (_isEditing)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              tooltip: 'Delete',
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: _pickLabel,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _label.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _label.color.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_label.icon, size: 14, color: _label.color),
                          const SizedBox(width: 6),
                          Text(
                            _label.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _label.color,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.expand_more_rounded,
                              size: 14, color: _label.color),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (timestamp != null)
                    Text(timestamp,
                        style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Title',
                  filled: false,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: null,
              ),
              const SizedBox(height: 6),
              Expanded(
                child: TextField(
                  controller: _contentController,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                      ),
                  decoration: const InputDecoration(
                    hintText: 'Start writing…',
                    filled: false,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: null,
                  expands: true,
                  keyboardType: TextInputType.multiline,
                  textAlignVertical: TextAlignVertical.top,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
