import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'task_repository.dart';
import '../models/task.dart';

class SharedPrefsTaskRepository implements TaskRepository {
  static const String _key = 'mytasks_sharedprefs';

  @override
  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null || jsonString.isEmpty) return [];
    final List<dynamic> raw = json.decode(jsonString) as List<dynamic>;
    return raw.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return Task.fromMap(map);
    }).toList();
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(tasks.map((t) => {'id': t.id, 'title': t.title, 'done': t.done ? 1 : 0}).toList());
    await prefs.setString(_key, jsonString);
  }

  @override
  Future<Task> addTask(Task task) async {
    final tasks = await loadTasks();
    final newId = DateTime.now().millisecondsSinceEpoch;
    final newTask = task.copyWith(id: newId);
    tasks.add(newTask);
    await saveTasks(tasks);
    return newTask;
  }

  @override
  Future<void> updateTask(Task task) async {
    final tasks = await loadTasks();
    final idx = tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      tasks[idx] = task;
      await saveTasks(tasks);
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    final tasks = await loadTasks();
    tasks.removeWhere((t) => t.id == id);
    await saveTasks(tasks);
  }
}
