import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/todo.dart';
import '../constants/color.dart';

class ToDoItem extends StatelessWidget {
  final ToDo todo;
  final Function(ToDo) onToDoChanged;
  final Function(String) onDeleteItem;
  final Function(ToDo) onEdit;

  const ToDoItem({
    Key? key,
    required this.todo,
    required this.onToDoChanged,
    required this.onDeleteItem,
    required this.onEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: ListTile(
        onTap: () {
          onToDoChanged(todo);
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        tileColor: Colors.white,
        leading: Icon(
          todo.isDone
              ? Icons.check_box
              : Icons.check_box_outline_blank,
          color: tdBlue,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              todo.title ?? '',
              style: TextStyle(
                fontSize: 16,
                color: tdBlack,
                decoration:
                todo.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
            if (todo.dueDateTime != null)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Row(
                  children: [
                    const SizedBox(width: 5),
                    Text(
                      DateFormat('MMM dd, yyyy - hh:mm a')
                          .format(todo.dueDateTime!),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getDateTimeColor(),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: tdBlue),
              onPressed: () => onEdit(todo),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: tdRed),
              onPressed: () => onDeleteItem(todo.id),
            ),
          ],
        ),
      ),
    );
  }

  Color _getDateTimeColor() {
    if (todo.dueDateTime == null) return tdGrey;

    final now = DateTime.now();
    final difference = todo.dueDateTime!.difference(now);

    if (difference.isNegative) {
      return tdRed; // overdue
    } else if (difference.inHours < 24) {
      return Colors.orange; // due soon
    } else {
      return tdGrey;
    }
  }
}
