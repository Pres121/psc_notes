import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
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
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete note?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            onPressed: () {
              NoteProvider.of(context).deleteNote(widget.existing!.id);
              Navigator.of(context).pop(); // close dialog
              Navigator.of(context).pop(); // close editor
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareNote(String format) async {
    final titleText = _titleController.text.trim();
    final contentText = _contentController.text.trim();
    final safeTitle = (titleText.isEmpty ? 'untitled_note' : titleText)
        .replaceAll(RegExp(r'[^a-zA-Z0-9_\- ]'), '_')
        .replaceAll(RegExp(r'\s+'), '_');

    final tempDir = await Directory.systemTemp.createTemp('psc_notes_share_');
    final filePath = '${tempDir.path}/$safeTitle.$format';
    final file = File(filePath);

    switch (format) {
      case 'txt':
        await file.writeAsString(_exportText());
        break;
      case 'html':
        await file.writeAsString(_exportHtml());
        break;
      case 'pdf':
        await _exportPdf(file);
        break;
      default:
        throw UnsupportedError('Unsupported share format: $format');
    }

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Shared from PSC Notes',
    );
  }

  String _exportText() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final lines = <String>[];

    if (title.isNotEmpty) {
      lines.add(title);
      lines.add('');
    }

    lines.add('Label: ${_label.label}');
    lines.add('Pinned: ${_pinned ? 'Yes' : 'No'}');
    if (widget.existing != null) {
      lines.add('Updated: ${DateFormat('MMM d, h:mm a').format(widget.existing!.updatedAt)}');
    }
    lines.add('');
    lines.add(content.isEmpty ? 'No content' : content);
    return lines.join('\n');
  }

  String _exportHtml() {
    final title = _escapeHtml(_titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : 'Untitled Note');
    final content = _escapeHtml(_contentController.text.trim().isEmpty
        ? 'No content'
        : _contentController.text.trim());
    final label = _escapeHtml(_label.label);

    return '''
<!DOCTYPE html>
<html>
  <head>
    <meta charset="utf-8" />
    <title>$title</title>
    <style>
      body { font-family: Arial, sans-serif; margin: 32px; color: #111827; }
      h1 { font-size: 30px; margin-bottom: 12px; }
      .meta { color: #4b5563; margin-bottom: 20px; }
      .content { white-space: pre-wrap; line-height: 1.6; }
    </style>
  </head>
  <body>
    <h1>$title</h1>
    <div class="meta">Label: $label | Pinned: ${_pinned ? 'Yes' : 'No'}</div>
    <div class="content">$content</div>
  </body>
</html>
''';
  }

  Future<void> _exportPdf(File file) async {
    final doc = pw.Document();
    final title = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : 'Untitled Note';
    final content = _contentController.text.trim().isEmpty
        ? 'No content'
        : _contentController.text.trim();

    doc.addPage(
      pw.MultiPage(
        pageFormat: pdf.PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              title,
              style: const pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Label: ${_label.label}'),
          pw.SizedBox(height: 8),
          pw.Text('Pinned: ${_pinned ? 'Yes' : 'No'}'),
          pw.SizedBox(height: 18),
          pw.Paragraph(text: content),
        ],
      ),
    );

    await file.writeAsBytes(await doc.save());
  }

  String _escapeHtml(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  void _pickLabel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Select Label', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                ...NoteLabel.values.map((label) {
                  final selected = label == _label;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          setState(() => _label = label);
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: selected
                                ? label.color.withValues(alpha: 0.12)
                                : AppColors.surfaceField,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? label.color
                                  : AppColors.divider,
                              width: selected ? 1.5 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: label.color.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(label.icon, size: 18, color: label.color),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                label.label,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                              ),
                              const Spacer(),
                              if (selected)
                                Icon(Icons.check_circle_rounded,
                                    size: 20, color: label.color),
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
        ),
        title: Text(_isEditing ? 'Edit Note' : 'New Note'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Share note',
            onSelected: (value) async {
              await _shareNote(value);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'txt',
                child: Row(
                  children: [
                    Icon(Icons.description_outlined),
                    SizedBox(width: 10),
                    Text('Share as TXT'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'html',
                child: Row(
                  children: [
                    Icon(Icons.code_rounded),
                    SizedBox(width: 10),
                    Text('Share as HTML'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'pdf',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf_rounded),
                    SizedBox(width: 10),
                    Text('Share as PDF'),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.ios_share_rounded, color: AppColors.textPrimary),
          ),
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
          const SizedBox(width: 8),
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
                        color: _label.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _label.color.withValues(alpha: 0.3)),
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
                  const SizedBox(width: 8),
                  if (timestamp != null)
                    Flexible(
                      child: Text(
                        timestamp,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
                decoration: const InputDecoration(
                  hintText: 'Title',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintStyle: TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: null,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TextField(
                  controller: _contentController,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                        height: 1.55,
                        color: AppColors.textPrimary,
                      ),
                  decoration: const InputDecoration(
                    hintText: 'Start writing your note here…',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintStyle: TextStyle(color: AppColors.textMuted),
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
