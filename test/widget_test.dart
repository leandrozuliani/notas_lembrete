import 'package:flutter_test/flutter_test.dart';
import 'package:notas_lembretes/models/note.dart';

void main() {
  test('Nota vai para o mapa e volta com os mesmos dados', () {
    final created = DateTime(2026, 3, 15, 10, 30);
    final reminder = DateTime(2026, 3, 16, 8, 0);
    final note = Note(
      id: 1,
      title: 'Estudar Flutter',
      content: 'Revisar sqflite e notificações',
      createdAt: created,
      reminderAt: reminder,
    );

    final restored = Note.fromMap(note.toMap());

    expect(restored.id, 1);
    expect(restored.title, 'Estudar Flutter');
    expect(restored.content, 'Revisar sqflite e notificações');
    expect(restored.createdAt, created);
    expect(restored.reminderAt, reminder);
    expect(formatDateTime(created), '15/03/2026 10:30');
  });

  test('Nota sem lembrete mantém a data nula', () {
    final note = Note(
      title: 'Lista de compras',
      content: 'Pão e café',
      createdAt: DateTime(2026, 1, 2, 9, 0),
    );

    final restored = Note.fromMap(note.toMap());

    expect(restored.id, isNull);
    expect(restored.reminderAt, isNull);
    expect(restored.toMap()['reminder_at'], isNull);
  });
}
