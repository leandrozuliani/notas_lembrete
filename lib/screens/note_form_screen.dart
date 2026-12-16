import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/note.dart';
import '../services/notification_service.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? note;

  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  int? _noteId;
  DateTime? _createdAt;
  DateTime? _reminder;
  DateTime? _originalReminder;
  bool _saving = false;

  bool get _isEditing => widget.note != null;

  bool get _hasPastReminder =>
      _reminder != null && !_reminder!.isAfter(DateTime.now());

  @override
  void initState() {
    super.initState();
    _noteId = widget.note?.id;
    _createdAt = widget.note?.createdAt;
    _reminder = widget.note?.reminderAt;
    _originalReminder = widget.note?.reminderAt;
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController =
        TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickReminder() async {
    await NotificationService.instance.requestPermissions();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    var initialDate = _reminder ?? now;
    if (initialDate.isBefore(today)) {
      initialDate = today;
    }

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
      locale: const Locale('pt', 'BR'),
      helpText: 'Data do lembrete',
      cancelText: 'Cancelar',
      confirmText: 'OK',
    );
    if (date == null || !mounted) return;

    final initialTime = TimeOfDay.fromDateTime(_reminder ?? now);
    final time = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: 'Horário do lembrete',
      cancelText: 'Cancelar',
      confirmText: 'OK',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (time == null || !mounted) return;

    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (!selected.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não é possível agendar um lembrete no passado.'),
        ),
      );
      return;
    }

    setState(() => _reminder = selected);
  }

  Future<void> _save() async {
    if (_saving) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha o título e o conteúdo.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final createdAt = _createdAt ?? DateTime.now();
      var note = Note(
        id: _noteId,
        title: title,
        content: content,
        createdAt: createdAt,
        reminderAt: _reminder,
      );

      final hasUpcomingReminder =
          note.reminderAt != null && note.reminderAt!.isAfter(DateTime.now());

      if (_noteId == null) {
        note = await DatabaseHelper.instance.insert(note);
        _noteId = note.id;
        _createdAt = note.createdAt;
      } else {
        if (hasUpcomingReminder || _reminder != _originalReminder) {
          await NotificationService.instance.cancel(_noteId!);
        }
        await DatabaseHelper.instance.update(note);
      }

      var notificationFailed = false;
      if (hasUpcomingReminder && note.id != null) {
        final scheduled = await NotificationService.instance.schedule(
          id: note.id!,
          title: note.title,
          body: note.content,
          when: note.reminderAt!,
        );
        notificationFailed = !scheduled;
      }

      if (!mounted) return;
      Navigator.pop(context, notificationFailed ? 'notif' : 'ok');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar a anotação.')),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir anotação'),
          content: const Text(
            'Deseja realmente excluir esta anotação? O lembrete vinculado também será cancelado.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || _noteId == null) return;

    await NotificationService.instance.cancel(_noteId!);
    await DatabaseHelper.instance.delete(_noteId!);
    if (!mounted) return;
    Navigator.pop(context, 'deleted');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar anotação' : 'Nova anotação'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Excluir',
              onPressed: _saving ? null : _confirmDelete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_createdAt != null) ...[
              Text(
                'Criada em ${formatDateTime(_createdAt!)}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Título',
                hintText: 'Ex.: Estudar para a prova',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 6,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: 'Conteúdo',
                hintText: 'Escreva sua anotação',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Text('Lembrete (opcional)', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              _hasPastReminder
                  ? 'Este lembrete já expirou.'
                  : 'Escolha uma data e um horário futuros para ser notificado no seu aparelho.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (_reminder == null)
              OutlinedButton.icon(
                onPressed: _saving ? null : _pickReminder,
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('Definir lembrete'),
              )
            else
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _hasPastReminder
                                ? Icons.notifications_outlined
                                : Icons.notifications_active,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _hasPastReminder
                                  ? 'Passou em ${formatDateTime(_reminder!)}'
                                  : formatDateTime(_reminder!),
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (!_hasPastReminder)
                            TextButton.icon(
                              onPressed: _saving ? null : _pickReminder,
                              icon: const Icon(Icons.edit_calendar_outlined),
                              label: const Text('Alterar'),
                            ),
                          TextButton.icon(
                            onPressed: _saving
                                ? null
                                : () => setState(() => _reminder = null),
                            icon: const Icon(Icons.notifications_off_outlined),
                            label: const Text('Remover lembrete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
