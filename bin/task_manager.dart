// Main entry point for Task Manager application
import 'dart:io';

import 'package:task_manager/task_manager.dart' as tm_pkg;
// Task model is exposed via the package's lib; not directly needed here

void main(List<String> arguments) {
  print('Welcome to Task Manager CLI!');
  print('Dart version: ${getDartVersion()}');
  runApp();
}

String getDartVersion() {
  return 'Dart ${Platform.version.split(' ')[0]}';
}

void runApp() {
  final manager = tm_pkg.TaskManager();
  const tasksFile = 'tasks.json';

  print('Task Manager is ready.');
  print('Type "help" for available commands.');

  while (true) {
    stdout.write('> ');
    final input = stdin.readLineSync();
    if (input == null) {
      // EOF (Ctrl+D)
      break;
    }
    final parts = input.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) continue;
    final cmd = parts[0].toLowerCase();
    final args = parts.length > 1 ? parts.sublist(1) : <String>[];

    switch (cmd) {
      case 'help':
        _printHelp();
        break;
      case 'exit':
      case 'quit':
        print('Goodbye.');
        return;
      case 'add':
        // Usage: add "title" [description]
        if (args.isEmpty) {
          print('Usage: add <title> [description]');
          break;
        }
        final title = args[0];
        final desc = args.length > 1 ? args.sublist(1).join(' ') : '';
        final t = manager.addTask(title: title, description: desc);
        print('Added: ${t.id}');
        break;
      case 'list':
        manager.printAll();
        break;
      case 'find':
        // Usage: find <query>
        if (args.isEmpty) {
          print('Usage: find <query>');
          break;
        }
        final q = args.join(' ');
        final results = manager.searchByTitle(q);
        if (results.isEmpty) {
          print('No tasks found for "$q".');
        } else {
          for (final r in results) print(r);
        }
        break;
      case 'remove':
      case 'delete':
        // Usage: remove <id>
        if (args.isEmpty) {
          print('Usage: remove <id>');
          break;
        }
        final id = args[0];
        final ok = manager.removeTask(id);
        print(ok ? 'Removed $id' : 'Task not found: $id');
        break;
      case 'edit':
        // Usage: edit <id> [title:<new>] [desc:<new>] [due:YYYY-MM-DD] [done:true|false]
        if (args.isEmpty) {
          print('Usage: edit <id> [title:<new>] [desc:<new>] [due:YYYY-MM-DD] [done:true|false]');
          break;
        }
        final id = args[0];
        final options = args.sublist(1);
        String? title;
        String? desc;
        DateTime? due;
        bool? done;
        for (final opt in options) {
          if (opt.startsWith('title:')) {
            title = opt.substring(6);
          } else if (opt.startsWith('desc:')) {
            desc = opt.substring(5);
          } else if (opt.startsWith('due:')) {
            final val = opt.substring(4);
            try {
              due = DateTime.parse(val);
            } catch (e) {
              print('Invalid due format. Use ISO yyyy-MM-dd or full ISO.');
            }
          } else if (opt.startsWith('done:')) {
            final val = opt.substring(5).toLowerCase();
            done = (val == 'true' || val == '1' || val == 'yes');
          }
        }
        final updated = manager.editTask(id, title: title, description: desc, dueDate: due, isCompleted: done);
        print(updated ? 'Updated $id' : 'Task not found: $id');
        break;
      case 'save':
        final path = args.isNotEmpty ? args[0] : tasksFile;
        final ok = manager.saveToFile(path);
        print(ok ? 'Saved to $path' : 'Failed to save to $path');
        break;
      case 'load':
        final path = args.isNotEmpty ? args[0] : tasksFile;
        final ok = manager.loadFromFile(path);
        print(ok ? 'Loaded from $path' : 'Failed to load from $path');
        break;
      default:
        print('Unknown command: $cmd');
        _printHelp();
    }
  }
}

void _printHelp() {
  print('Available commands:');
  print('  help                    Show this help');
  print('  add <title> [desc]      Add a task');
  print('  list                    List all tasks');
  print('  find <query>            Search tasks by title');
  print('  edit <id> [title:<t>] [desc:<d>] [due:YYYY-MM-DD] [done:true|false]');
  print('                          Edit a task by id');
  print('  remove <id>             Remove task by id');
  print('  save [path]             Save tasks to JSON file (default: tasks.json)');
  print('  load [path]             Load tasks from JSON file (default: tasks.json)');
  print('  exit | quit             Exit the program');
}