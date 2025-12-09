import 'package:flutter/material.dart';

class Task {
  int? id;
  String title;
  String? description;
  bool completed;
  DateTime? deadline;
  TaskColor? color;

  Task({
    this.id,
    required this.title,
    this.description,
    this.completed = false,
    this.color = TaskColor.cyan,
    this.deadline,
  });

  Color getTaskColor() {
    switch(color!) {
      case TaskColor.red: return Colors.red.shade100;
      case TaskColor.blue: return Colors.blue.shade100;
      case TaskColor.cyan: return Colors.cyan.shade100;
      case TaskColor.orange: return Colors.orange.shade100;
      case TaskColor.green: return Colors.green.shade100;
      case TaskColor.yellow: return Colors.yellow.shade100;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'completed': completed ? 1 : 0,
      'deadline': deadline?.millisecondsSinceEpoch,
      'color': color?.name
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      completed: map['completed'] == 0 
        ? false
        : true,
      deadline: map['deadline'] != null
        ? DateTime.fromMillisecondsSinceEpoch(map['deadline']) 
        : null,
      color: TaskColor.values.firstWhere((c) => c.name == map['color'])   
    );
  }
}

enum TaskColor {
  red, blue, cyan, orange, green, yellow
}

Color getTaskColor(TaskColor color) {
    switch(color) {
      case TaskColor.red: return Colors.red.shade100;
      case TaskColor.blue: return Colors.blue.shade100;
      case TaskColor.cyan: return Colors.cyan.shade100;
      case TaskColor.orange: return Colors.orange.shade100;
      case TaskColor.green: return Colors.green.shade100;
      case TaskColor.yellow: return Colors.yellow.shade100;
    }
  }