import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/models/task.dart';

class TaskForm extends StatefulWidget {
  final Function onSave;
  const TaskForm({super.key, required this.onSave});

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final Map<String, TextEditingController> _controllers = {
    "title": TextEditingController(),
    "description": TextEditingController(),
    "deadline": TextEditingController(),
  };

  TaskColor selectedColor = TaskColor.cyan;
  DateTime dateTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _controllers["deadline"]!.text = _getFormattedDateTime(DateTime.now());
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      currentDate: _controllers["deadline"]!.text.isEmpty ? DateTime.now() : DateFormat.yMMMd().parse(_controllers["deadline"]!.text),
    );

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!
        );
      },
    );

    if(pickedDate != null) {
        if(pickedTime != null) {
          dateTime = pickedDate.copyWith(hour: pickedTime.hour, minute: pickedTime.minute);
        }

        setState(() {
          _controllers["deadline"]!.text = _getFormattedDateTime(dateTime); 
        });
    }
  }

  String _getFormattedDateTime(DateTime datetime) {
    return '${DateFormat.yMMMd().format(datetime)}, ${DateFormat.Hm().format(datetime)}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: _controllers["title"],
          decoration: InputDecoration(
            hint: Text("Название"),
            icon: Icon(Icons.title_outlined),
          ),
        ),
        TextFormField(
          controller: _controllers["description"],
          minLines: 1,
          maxLines: null,
          decoration: InputDecoration(
            hint: Text("Описание"),
            icon: Icon(Icons.description_outlined),
          ),
        ),
        TextFormField(
          controller: _controllers["deadline"],
          readOnly: true,
          decoration: InputDecoration(
            hint: Text("Срок исполнения"),
            icon: Icon(Icons.watch_later_outlined),
          ),
          onTap: () {
            _selectDate(context);
          },
        ),
        SizedBox(height: 16.0,),
        GridView.builder(
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6, crossAxisSpacing: 16, mainAxisSpacing: 16),
          itemCount: TaskColor.values.length,
          itemBuilder: (BuildContext context, int index) {
            var itemColor = TaskColor.values.elementAt(index);

            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedColor = itemColor;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: getTaskColor(itemColor),
                  border: BoxBorder.all(
                    width: itemColor == selectedColor ? 3 : 0,
                    color: itemColor == selectedColor ? Colors.black12 : getTaskColor(itemColor),
                  ),
                  borderRadius: BorderRadius.circular(10)
                ),
              ),
            );
          }
        ),
        SizedBox(height: 16.0,),
        Divider(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            spacing: 16.0,
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text("Отмена")
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final Task task = Task(
                      title: _controllers["title"]!.text,
                      description: _controllers["description"]!.text,
                      color: selectedColor,
                      deadline: dateTime
                    );
                    widget.onSave(task);
                    Navigator.of(context).pop();
                  },
                  child: Text("Добавить")
                ),
              ),
            ],
          ),
        )
      ]
    );
  }
}