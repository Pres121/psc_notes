import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../data/note_store.dart';
import '../../models/note.dart';
import 'label_notes_screen.dart';

class LabelsScreen extends StatelessWidget {
  const LabelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = NoteProvider.of(context);

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Text('Labels', style: Theme.of(context).textTheme.headlineMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Text(
              'Browse your notes by label.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.25,
              children: NoteLabel.values.map((label) {
                final count = store.countForLabel(label);
                return _LabelCard(
                  label: label,
                  count: count,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LabelNotesScreen(label: label),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabelCard extends StatelessWidget {
  final NoteLabel label;
  final int count;
  final VoidCallback onTap;

  const _LabelCard({required this.label, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = label.color;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        splashColor: color.withValues(alpha: 0.08),
        highlightColor: color.withValues(alpha: 0.04),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: glowShadow(color, opacity: 0.16),
                ),
                child: Icon(label.icon, color: color, size: 22),
              ),
              const Spacer(),
              Text(label.label, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                '$count note${count == 1 ? '' : 's'}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
