import 'package:flutter/material.dart';

import '../models/note.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = note.content.trim().replaceAll(RegExp(r'\s+'), ' ');
    final reminder = note.reminderAt;
    final reminderInFuture =
        reminder != null && reminder.isAfter(DateTime.now());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                preview.isEmpty ? 'Sem conteúdo' : preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.event_note_outlined,
                    size: 16,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Criada em ${formatDateTime(note.createdAt)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              if (reminder != null) ...[
                const SizedBox(height: 10),
                Chip(
                  avatar: Icon(
                    reminderInFuture
                        ? Icons.notifications_active
                        : Icons.notifications_outlined,
                    size: 18,
                  ),
                  label: Text(
                    reminderInFuture
                        ? formatReminder(reminder)
                        : 'Passou · ${formatReminder(reminder)}',
                  ),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: reminderInFuture
                      ? theme.colorScheme.secondaryContainer
                      : theme.colorScheme.surfaceVariant,
                  side: BorderSide.none,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
