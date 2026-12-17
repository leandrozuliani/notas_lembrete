import 'package:intl/intl.dart';

class Note {
  final int? id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime? reminderAt;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.reminderAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'reminder_at': reminderAt?.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    final rawId = map['id'];
    final rawReminder = map['reminder_at'];

    return Note(
      id: rawId == null ? null : (rawId as num).toInt(),
      title: map['title'] as String,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      reminderAt: rawReminder == null
          ? null
          : DateTime.parse(rawReminder as String),
    );
  }
}

String formatDateTime(DateTime date) {
  return DateFormat('dd/MM/yyyy HH:mm').format(date);
}

String formatReminder(DateTime date) {
  const weekdays = ['seg.', 'ter.', 'qua.', 'qui.', 'sex.', 'sáb.', 'dom.'];
  const months = [
    'jan.',
    'fev.',
    'mar.',
    'abr.',
    'mai.',
    'jun.',
    'jul.',
    'ago.',
    'set.',
    'out.',
    'nov.',
    'dez.',
  ];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${weekdays[date.weekday - 1]}, ${date.day} de ${months[date.month - 1]}  $hour:$minute';
}
