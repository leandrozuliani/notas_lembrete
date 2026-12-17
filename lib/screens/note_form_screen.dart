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
  late final DateTime _openedAt;
  bool _saving = false;
  String? _reminderError;

  bool get _isEditing => widget.note != null;

  bool get _hasPastReminder =>
      _reminder != null && !_reminder!.isAfter(DateTime.now());

  bool get _keepingPastReminder {
    final original = _originalReminder;
    final current = _reminder;
    if (original == null || current == null) return false;
    if (original.isAfter(_openedAt)) return false;
    return _sameMinute(current, original);
  }

  bool _sameMinute(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day &&
        a.hour == b.hour &&
        a.minute == b.minute;
  }

  bool _sameReminder(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == null && b == null;
    return _sameMinute(a, b);
  }

  @override
  void initState() {
    super.initState();
    _openedAt = DateTime.now();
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
    await NotificationService.instance.ensureExactAlarmPermission();
    if (!mounted) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final suggested = now.add(const Duration(minutes: 5));
    final base = _reminder != null && _reminder!.isAfter(now) ? _reminder! : suggested;

    var initialDate = DateTime(base.year, base.month, base.day);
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

    final initialTime = TimeOfDay.fromDateTime(base);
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

    setState(() {
      _reminder = selected;
      _reminderError = null;
    });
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

    final reminderIsPast =
        _reminder != null && !_reminder!.isAfter(DateTime.now());
    if (reminderIsPast && !_keepingPastReminder) {
      setState(() => _reminderError = 'Esse horário já passou.');
      return;
    }

    setState(() {
      _saving = true;
      _reminderError = null;
    });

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
      final reminderChanged = !_sameReminder(_reminder, _originalReminder);

      if (_noteId == null) {
        note = await DatabaseHelper.instance.insert(note);
        _noteId = note.id;
        _createdAt = note.createdAt;
      } else {
        await DatabaseHelper.instance.update(note);
        if (hasUpcomingReminder || reminderChanged) {
          await NotificationService.instance.cancel(_noteId!);
        }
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
            Text('Horário do lembrete', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              _hasPastReminder
                  ? 'Esse horário já passou. Dá para editar a nota ou escolher outro.'
                  : 'Opcional. Escolha uma data e um horário futuros.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (_reminder == null)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(51),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: _saving ? null : _pickReminder,
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('Definir horário'),
              )
            else
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Flexible(
                                  child: Text(
                                    formatReminder(_reminder!),
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                TextButton(
                                  onPressed: _saving ? null : _pickReminder,
                                  child: const Text('Alterar'),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remover horário',
                            onPressed: _saving
                                ? null
                                : () => setState(() {
                                      _reminder = null;
                                      _reminderError = null;
                                    }),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      if (_reminderError != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                          child: Text(
                            _reminderError!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 28),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(51),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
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
