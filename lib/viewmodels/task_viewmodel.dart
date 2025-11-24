import 'package:flutter/material.dart';
import '../models/task.dart';
import '../repos/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository repository;

  TaskViewModel({required this.repository});

  List<Task> _tasks = [];
  List<Task> get tasks => _tasks;

  bool _loading = true;
  bool get loading => _loading;

  String _error = '';
  String get error => _error;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _tasks = await repository.loadTasks();
      _error = '';
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> add(String title) async {
    final t = Task(title: title);
    final newTask = await repository.addTask(t);
    _tasks.insert(0, newTask);
    notifyListeners();
  }

  Future<void> toggle(Task task) async {
    final updated = task.copyWith(done: !task.done);
    await repository.updateTask(updated);
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx >= 0) _tasks[idx] = updated;
    notifyListeners();
  }

  Future<void> remove(Task task) async {
    if (task.id != null) {
      await repository.deleteTask(task.id!);
    } else {
      _tasks.removeWhere((t) => t.title == task.title);
      await repository.saveTasks(_tasks);
    }
    _tasks.removeWhere((t) => t.id == task.id);
    notifyListeners();
  }

  Future<void> saveAll() async {
    await repository.saveTasks(_tasks);
  }
}
