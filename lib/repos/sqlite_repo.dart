import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'task_repository.dart';
import '../models/task.dart';

class SqliteTaskRepository implements TaskRepository {
  static const _dbName = 'mytasks.db';
  static const _tableName = 'tasks';
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(join(dbPath, _dbName), version: 1, onCreate: _onCreate);
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        done INTEGER NOT NULL
      )
    ''');
  }

  @override
  Future<Task> addTask(Task task) async {
    final db = await database;
    final id = await db.insert(_tableName, {'title': task.title, 'done': task.done ? 1 : 0});
    return task.copyWith(id: id);
  }

  @override
  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<Task>> loadTasks() async {
    final db = await database;
    final rows = await db.query(_tableName, orderBy: 'id DESC');
    return rows.map((r) => Task.fromMap(r)).toList();
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(_tableName);
      for (final t in tasks) {
        await txn.insert(_tableName, {'title': t.title, 'done': t.done ? 1 : 0});
      }
    });
  }

  @override
  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update(_tableName, {'title': task.title, 'done': task.done ? 1 : 0}, where: 'id = ?', whereArgs: [task.id]);
  }
}
