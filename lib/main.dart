import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/db.dart';
import 'package:to_do_app/widgets/task_form.dart';
import 'package:to_do_app/widgets/task_list.dart';

void main() async {
  await initializeDateFormatting("ru_RU", null);
  Intl.defaultLocale = "ru_RU";

  runApp(MaterialApp(home: MainApp()));
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Task> _tasks = [];
  String _searchedValue = "";
  List<Task> _searchedTasks = [];

  Future<void> _loadTasks() async {
    final tasks = await _db.getTasks();
    setState(() {
      _tasks = tasks;
    });
  }

  Future<void> _addTask(Task task) async {
    await _db.insertTask(task);
    setState(() {
      _tasks.add(task);
      sortTasks();
    });
  }

  Future<void> _deleteTask(int taskId) async {
    await _db.deleteTask(taskId);
    setState(() {
      _tasks.removeWhere((task) => task.id == taskId);
      sortTasks();
    });
  }

  Future<void> _searchTask(String value) async {
    await Future.delayed(const Duration(milliseconds: 100));
    setState(() {
      _searchedValue = value;
      _searchedTasks = _tasks
          .where(
            (task) => task.title.toLowerCase().contains(value.toLowerCase()),
          )
          .toList();
    });
  }

  void sortTasks() {
    _tasks.sort(
      (a, b) => a.deadline!.millisecondsSinceEpoch.compareTo(
        b.deadline!.millisecondsSinceEpoch,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text("Задачи")),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Builder(
                builder: (BuildContext context) {
                  if (_tasks.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: SearchBar(
                        leading: Icon(Icons.search),
                        hintText: "Начните вводить текст",
                        shadowColor: WidgetStatePropertyAll(Colors.transparent),
                        onChanged: _searchTask,
                      ),
                    );
                  }

                  return SizedBox();
                },
              ),

              SizedBox(height: 16.0),

              Builder(
                builder: (BuildContext context) {
                  if (_searchedValue.isNotEmpty && _searchedTasks.isNotEmpty) {
                    return TaskList(
                      tasks: _searchedTasks,
                      onChecked: (index) {
                        setState(() {
                          _tasks.elementAt(index).completed = true;
                        });
                      },
                      onDelete: (taskId) {
                        _deleteTask(taskId);
                      },
                    );
                  }

                  if (_searchedValue.isNotEmpty && _searchedTasks.isEmpty) {
                    return SizedBox(
                      height: 48.0,
                      child: Center(
                        child: Text(
                          "Такой задачи нет",
                          style: TextStyle(color: Colors.black45),
                        ),
                      ),
                    );
                  }

                  if (_tasks.isNotEmpty) {
                    return TaskList(
                      tasks: _tasks,
                      onChecked: (index) {
                        setState(() {
                          _tasks.elementAt(index).completed = true;
                        });
                      },
                      onDelete: (taskId) {
                        _deleteTask(taskId);
                      },
                    );
                  }

                  return SizedBox(
                    height: 48.0,
                    child: Center(
                      child: Text(
                        "Добавьте новую задачу",
                        style: TextStyle(color: Colors.black45),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        floatingActionButton: IconButton.filled(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (BuildContext context) {
                return SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16.0,
                      24.0,
                      16.0,
                      MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Новая задача", style: TextStyle(fontSize: 18.0)),
                        TaskForm(
                          onSave: (task) {
                            _addTask(task);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          icon: Icon(Icons.add),
        ),
      ),
    );
  }
}
