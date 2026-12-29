import 'package:flutter_test/flutter_test.dart';
import 'package:notas_lembretes/models/note.dart';

void main() {
  group('formatReminder', () {
    test('deve exibir quinta-feira com dia, mês abreviado e horário', () {
      final reminder = DateTime(2026, 12, 17, 11, 44);
      expect(formatReminder(reminder), 'qui., 17 de dez.  11:44');
    });

    test('deve preencher hora e minuto com zero à esquerda quando for preciso', () {
      final reminder = DateTime(2026, 3, 2, 8, 5);
      expect(formatReminder(reminder), 'seg., 2 de mar.  08:05');
    });

    test('deve abreviar domingo como dom.', () {
      final reminder = DateTime(2026, 12, 20, 19, 0);
      expect(formatReminder(reminder), 'dom., 20 de dez.  19:00');
    });

    test('deve abreviar janeiro como jan.', () {
      final reminder = DateTime(2026, 1, 15, 7, 30);
      expect(formatReminder(reminder), 'qui., 15 de jan.  07:30');
    });

    test('deve manter o acento em sáb. para lembrete de sábado', () {
      final reminder = DateTime(2026, 12, 19, 10, 15);
      expect(formatReminder(reminder), 'sáb., 19 de dez.  10:15');
    });
  });

  group('formatDateTime', () {
    test('deve exibir dia e mês da criação sempre com dois dígitos', () {
      final created = DateTime(2026, 1, 5, 9, 7);
      expect(formatDateTime(created), '05/01/2026 09:07');
    });
  });

  group('Note', () {
    test('deve ler id inteiro quando o banco devolver número decimal', () {
      final note = Note.fromMap({
        'id': 7.0,
        'title': 'Prova',
        'content': 'Capítulo 3',
        'created_at': '2026-04-10T14:00:00.000',
        'reminder_at': null,
      });

      expect(note.id, 7);
    });

    test('deve gravar lembrete no mapa em ISO-8601', () {
      final reminder = DateTime(2026, 6, 20, 18, 30);
      final note = Note(
        title: 'Consulta',
        content: 'Levar exames',
        createdAt: DateTime(2026, 6, 1, 10, 0),
        reminderAt: reminder,
      );

      expect(note.toMap()['reminder_at'], reminder.toIso8601String());
    });

    test('deve voltar sem id depois de serializar nota que ainda não foi persistida', () {
      final reminder = DateTime(2026, 8, 9, 16, 0);
      final note = Note(
        title: 'Reunião',
        content: 'Sala 2',
        createdAt: DateTime(2026, 8, 1, 9, 0),
        reminderAt: reminder,
      );

      final restored = Note.fromMap(note.toMap());

      expect(restored.id, isNull);
      expect(restored.reminderAt, reminder);
    });

    test('deve preservar acentos em título e conteúdo na ida e volta pelo mapa', () {
      final note = Note(
        title: 'Anotação',
        content: 'Revisar a apresentação',
        createdAt: DateTime(2026, 5, 3, 12, 0),
      );

      final restored = Note.fromMap(note.toMap());

      expect(restored.title, 'Anotação');
      expect(restored.content, 'Revisar a apresentação');
    });
  });
}