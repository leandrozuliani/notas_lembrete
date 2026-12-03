import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';

/// Acesso simples ao SQLite. Uma instância só, para não abrir o banco toda hora.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'notes.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            created_at TEXT NOT NULL,
            reminder_at TEXT
          )
        ''');
      },
    );
  }

  Future<Note> insert(Note note) async {
    final db = await database;
    final data = note.toMap()..remove('id');
    final id = await db.insert('notes', data);

    return Note(
      id: id,
      title: note.title,
      content: note.content,
      createdAt: note.createdAt,
      reminderAt: note.reminderAt,
    );
  }

  Future<List<Note>> getAll() async {
    final db = await database;
    final rows = await db.query('notes');
    return rows.map((row) => Note.fromMap(row)).toList();
  }

  Future<int> update(Note note) async {
    final db = await database;
    return db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
