import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import 'note_form_screen.dart';

enum NoteSort { creation, reminder }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _notes = [];
  NoteSort _sort = NoteSort.creation;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await DatabaseHelper.instance.getAll();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _applySort();
      _loading = false;
    });
  }

  void _applySort() {
    if (_sort == NoteSort.creation) {
      _notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return;
    }

    final now = DateTime.now();

    // 0 = lembrete futuro, 1 = lembrete que já passou, 2 = sem lembrete.
    int group(Note note) {
      if (note.reminderAt == null) return 2;
      if (note.reminderAt!.isAfter(now)) return 0;
      return 1;
    }

    _notes.sort((a, b) {
      final byGroup = group(a).compareTo(group(b));
      if (byGroup != 0) return byGroup;

      if (a.reminderAt == null || b.reminderAt == null) {
        return b.createdAt.compareTo(a.createdAt);
      }

      // Futuros: o mais próximo primeiro. Passados: o mais recente primeiro.
      if (group(a) == 0) {
        return a.reminderAt!.compareTo(b.reminderAt!);
      }
      return b.reminderAt!.compareTo(a.reminderAt!);
    });
  }

  void _changeSort(NoteSort sort) {
    setState(() {
      _sort = sort;
      _applySort();
    });
  }

  Future<void> _openForm([Note? note]) async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => NoteFormScreen(note: note),
      ),
    );

    if (!mounted) return;
    await _loadNotes();
    if (!mounted) return;

    if (result == 'notif') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Anotação salva, mas a notificação não foi agendada. Verifique as permissões do app.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas anotações'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nova nota'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ordenar por',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Data de criação'),
                      selected: _sort == NoteSort.creation,
                      onSelected: (_) => _changeSort(NoteSort.creation),
                    ),
                    ChoiceChip(
                      label: const Text('Data do lembrete'),
                      selected: _sort == NoteSort.reminder,
                      onSelected: (_) => _changeSort(NoteSort.reminder),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _sort == NoteSort.creation
                      ? 'Mais recentes primeiro'
                      : 'Próximos lembretes primeiro',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.note_alt_outlined,
                size: 72,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                'Nenhuma anotação ainda',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Toque em Nova nota para criar a primeira. Se quiser, defina um lembrete com data e hora.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotes,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 96),
        itemCount: _notes.length,
        itemBuilder: (context, index) {
          final note = _notes[index];
          return NoteCard(
            key: ValueKey(note.id),
            note: note,
            onTap: () => _openForm(note),
          );
        },
      ),
    );
  }
}
