import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/models/task.dart';

class TaskList extends StatefulWidget {
  final List<Task> tasks;
  final Function onDelete;
  final Function onChecked;
  const TaskList({
    super.key,
    required this.tasks,
    required this.onDelete,
    required this.onChecked,
  });

  @override
  State<TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<TaskList> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: widget.tasks.length,
      itemBuilder: (context, index) {
        var itemTask = widget.tasks.elementAt(index);

        return Slidable(
          enabled: !itemTask.completed,
          startActionPane: ActionPane(
            motion: ScrollMotion(),
            children: [
              SlidableAction(
                icon: Icons.check_circle,
                backgroundColor: Colors.green,
                onPressed: (BuildContext context) {
                  widget.onChecked(index);
                },
              ),
            ],
          ),
          endActionPane: ActionPane(
            motion: ScrollMotion(),
            children: [
              SlidableAction(
                icon: Icons.delete_outline,
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                onPressed: (BuildContext context) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return Dialog(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 16.0,
                            children: [
                              Text(
                                "Удалить задачу",
                                style: TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "Задача ${itemTask.title} будет удалена из списка задач",
                                style: TextStyle(color: Colors.black54),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 8.0,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    style: ButtonStyle(
                                      foregroundColor: WidgetStatePropertyAll(
                                        Colors.black54,
                                      ),
                                    ),
                                    child: Text("Отмена"),
                                  ),
                                  FilledButton(
                                    onPressed: () {
                                      widget.onDelete(itemTask.id!);
                                      Navigator.of(context).pop();
                                    },
                                    style: ButtonStyle(
                                      backgroundColor: WidgetStatePropertyAll(
                                        Colors.red.shade300,
                                      ),
                                    ),
                                    child: Text("Удалить"),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          child: ListTile(
            enabled: itemTask.completed == false,
            leading: Container(
              width: 5.0,
              height: 40.0,
              color: itemTask.getTaskColor(),
            ),
            title: Text(itemTask.title),
            subtitle: Text(
              'до ${DateFormat.yMMMd().format(itemTask.deadline!)}, ${DateFormat.Hm().format(itemTask.deadline!)}',
            ),
          ),
        );
      },
    );
  }
}
