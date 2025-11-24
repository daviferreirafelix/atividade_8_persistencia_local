import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'task_repository.dart';
import '../models/task.dart';
import 'package:path/path.dart' as p;

class FileTaskRepository implements TaskRepository {
  final String fileName;

  FileTaskRepository({this.fileName = 'tasks.json'});

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, fileName);
    return File(path);
  }

  @override
  Future<List<Task>> loadTasks() async {
    try {
      final f = await _file();
      if (!await f.exists()) return [];
      final s = await f.readAsString();
      if (s.isEmpty) return [];
      final list = json.decode(s) as List<dynamic>;
      return list.map((e) => Task.fromMap(Map<String, dynamic>.from(e as Map))).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _write(List<Task> tasks) async {
    final f = await _file();
    final jsonString = json.encode(tasks.map((t) => {'id': t.id, 'title': t.title, 'done': t.done ? 1 : 0}).toList());
    await f.writeAsString(jsonString);
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async => _write(tasks);

  @override
  Future<Task> addTask(Task task) async {
    final tasks = await loadTasks();
    final newId = DateTime.now().millisecondsSinceEpoch;
    final newTask = task.copyWith(id: newId);
    tasks.add(newTask);
    await _write(tasks);
    return newTask;
  }

  @override
  Future<void> updateTask(Task task) async {
    final tasks = await loadTasks();
    final idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      tasks[idx] = task;
      await _write(tasks);
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    final tasks = await loadTasks();
    tasks.removeWhere((t) => t.id == id);
    await _write(tasks);
  }
}
