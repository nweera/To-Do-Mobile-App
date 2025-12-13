import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/color.dart';
import '../model/todo.dart';
import '../widgets/todo_item.dart';
import '../services/notification_service.dart';
import '../db/todo_database.dart';




class Home extends StatefulWidget {
  Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<ToDo> todosList = [];
  List<ToDo> _foundToDo = [];
  final _todoController = TextEditingController();

  DateTime? _selectedDateTime;
  Future<void> _loadTodos() async {
    final todos = await TodoDatabase.instance.getAllTodos();
    setState(() {
      todosList = todos;
      _foundToDo = todos;
    });
  }


  @override
  void initState() {
    super.initState();
    _loadTodos();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tdBGColor,
      appBar: buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              child: Column(
                children: [
                  searchBox(),
                  Expanded(
                    child: ListView(
                      children: [

                        Container(
                          margin: EdgeInsets.only(top: 50, bottom: 20),
                          child: Text(
                            "All To Dos",
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (_foundToDo.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 100), // Adjust spacing
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.task_alt,
                                    color: tdBlue.withOpacity(0.7),
                                    size: 60,
                                  ),
                                  SizedBox(height: 15),
                                  Text(
                                    'No tasks yet!',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: tdBlue,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Add a new task using the input box below.',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: tdGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else // If tasks exist, show the list
                          for (ToDo todoo in _foundToDo.reversed)
                            ToDoItem(
                              todo: todoo,
                              onToDoChanged: _handleToDoChange,
                              onDeleteItem: _deleteToDoItem,
                              onEdit: _showEditTodoDialog,
                            ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 2,
                  blurRadius: 10,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Date/Time display chip
                if (_selectedDateTime != null)
                  Container(
                    margin: EdgeInsets.only(bottom: 15),
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    decoration: BoxDecoration(
                      color: tdBlue.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tdBlue.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.event, size: 20, color: tdBlue),
                            SizedBox(width: 10),
                            Text(
                              DateFormat('MMM dd, yyyy - hh:mm a').format(_selectedDateTime!),
                              style: TextStyle(
                                color: tdBlue,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _selectedDateTime = null;
                            });
                          },
                          child: Icon(Icons.close, size: 20, color: tdBlue),
                        ),
                      ],
                    ),
                  ),
                // Input row with prominent date button
                Row(
                  children: [
                    // Date/Time picker button - more prominent
                    Container(
                      decoration: BoxDecoration(
                        color: tdBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: tdBlue.withOpacity(0.3)),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.calendar_today, color: tdBlue),
                        onPressed: _selectDateTime,
                        iconSize: 24,
                        tooltip: 'Set date and time',
                      ),
                    ),
                    SizedBox(width: 10),
                    // Text input
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                        decoration: BoxDecoration(
                          color: tdBGColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: _todoController,
                          decoration: InputDecoration(
                            hintText: 'Add a new todo item',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    // Add button
                    ElevatedButton(
                      child: Text(
                        '+',
                        style: TextStyle(fontSize: 35),
                      ),
                      onPressed: () {
                        _addToDoItem(_todoController.text);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tdBlue,
                        foregroundColor: Colors.white,
                        minimumSize: Size(60, 60),
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<DateTime?> _pickDateTime(DateTime? initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (date == null) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: initial != null
          ? TimeOfDay.fromDateTime(initial)
          : TimeOfDay.now(),
    );

    if (time == null) return null;

    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  Future<void> _selectDateTime() async {
    final pickedDateTime = await _pickDateTime(_selectedDateTime);
    if (pickedDateTime != null) {
      setState(() {
        _selectedDateTime = pickedDateTime;
      });
    }
  }

  Future<void> _handleToDoChange(ToDo todo) async {
    setState(() {
      todo.isDone = !todo.isDone;
    });

    // 🔹 persist change
    await TodoDatabase.instance.updateTodo(todo);
    await _loadTodos();

    // 🔔 notify only when completed
    if (todo.isDone) {
      NotificationService.showInstantNotification(
        title: 'Task Completed 🎉',
        body: todo.title ?? '',
      );
    }
  }



  Future<void> _deleteToDoItem(String id) async {
    final deletedTodo =
    todosList.firstWhere((item) => item.id == id);

    setState(() {
      todosList.removeWhere((item) => item.id == id);
    });

    // 🔹 delete from database
    await TodoDatabase.instance.deleteTodo(id);
    await _loadTodos();

    // 🔔 notify
    NotificationService.showInstantNotification(
      title: 'Task Deleted 🗑️',
      body: deletedTodo.title ?? '',
    );
  }


  Future<void> _addToDoItem(String toDo) async {
    if (toDo.isNotEmpty) {
      final newTodo = ToDo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: toDo,
        dueDateTime: _selectedDateTime,
        isDone: false,
      );

      // 🔹 insert into database
      await TodoDatabase.instance.insertTodo(newTodo);

      // 🔹 reload from DB (single source of truth)
      await _loadTodos();

      // 🔔 INSTANT NOTIFICATION
      NotificationService.showInstantNotification(
        title: 'Task Added ✅',
        body: toDo,
      );

      _todoController.clear();
      _selectedDateTime = null;
    }
  }


  void _showEditTodoDialog(ToDo todo) {
    TextEditingController editController =
    TextEditingController(text: todo.title);

    DateTime? editedDateTime = todo.dueDateTime;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit Task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: editController,
                    decoration: InputDecoration(
                      hintText: 'Task title',
                    ),
                  ),
                  SizedBox(height: 15),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 18, color: tdBlue),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          editedDateTime == null
                              ? 'No date'
                              : DateFormat('MMM dd, yyyy - hh:mm a')
                              .format(editedDateTime!),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit, color: tdBlue),
                        onPressed: () async {
                          final picked = await _pickDateTime(editedDateTime);
                          if (picked != null) {
                            setDialogState(() {
                              editedDateTime = picked;
                            });
                          }
                        },
                      )
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: Text('Cancel'),
                  onPressed: () => Navigator.pop(context),
                ),
                ElevatedButton(
                  child: Text('Update'),
                  onPressed: () async {
                    // 🔹 update object
                    todo.title = editController.text;
                    todo.dueDateTime = editedDateTime;

                    // 🔹 persist to DB
                    await TodoDatabase.instance.updateTodo(todo);

                    // 🔹 reload list from DB
                    await _loadTodos();

                    Navigator.pop(context);
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }


  void _runFilter(String enteredKeyword) {
    List<ToDo> results = [];
    if (enteredKeyword.isEmpty) {
      results = todosList;
    } else {
      results = todosList
          .where((item) => item.title
          .toLowerCase()
          .contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _foundToDo = results;
    });
  }

  Widget searchBox() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        onChanged: (value) => _runFilter(value),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.all(0),
          prefixIcon: Icon(
            Icons.search,
            color: tdGrey,
            size: 20,
          ),
          prefixIconConstraints: BoxConstraints(
            maxHeight: 20,
            minWidth: 25,
          ),
          border: InputBorder.none,
          hintText: 'Search',
          hintStyle: TextStyle(color: tdGrey),
        ),
      ),
    );
  }

  AppBar buildAppBar() {
    return AppBar(
      backgroundColor: tdBGColor,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: 40,
            width: 40,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: Image.asset('assets/images/icon.png'),
            ),
          )
        ],
      ),
    );
  }
}