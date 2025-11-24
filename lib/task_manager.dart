import 'dart:convert';
import 'dart:io';

import 'task_model.dart';

class TaskManager {
  final List<Task> _tasks = [];

  List<Task> get tasks => List.unmodifiable(_tasks);

  Task addTask({required String title, String description = '', DateTime? dueDate}) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final t = Task(id: id, title: title, description: description, dueDate: dueDate);
    _tasks.add(t);
    return t;
  }

  bool editTask(String id,
      {String? title, String? description, DateTime? dueDate, bool? isCompleted}) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return false;
    _tasks[idx].update(title: title, description: description, dueDate: dueDate, isCompleted: isCompleted);
    return true;
  }

  List<Task> searchByTitle(String query) {
    final q = query.toLowerCase();
    return _tasks.where((t) => t.title.toLowerCase().contains(q)).toList();
  }

  bool removeTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return false;
    _tasks.removeAt(idx);
    return true;
  }

  void printAll() {
    if (_tasks.isEmpty) {
      print('No tasks.');
      return;
    }
    for (final t in _tasks) {
      print(t);
    }
  }

  bool saveToFile(String path) {
    try {
      final file = File(path);
      final list = _tasks.map((t) => t.toJson()).toList();
      file.writeAsStringSync(JsonEncoder.withIndent('  ').convert(list));
      return true;
    } catch (e) {
      return false;
    }
  }

  bool loadFromFile(String path) {
    try {
      final file = File(path);
      if (!file.existsSync()) return false;
      final content = file.readAsStringSync();
      final data = jsonDecode(content) as List<dynamic>;
      _tasks.clear();
      for (final item in data) {
        final map = item as Map<String, dynamic>;
        _tasks.add(Task.fromJson(map));
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}