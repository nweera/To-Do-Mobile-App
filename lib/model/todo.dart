class ToDo {
  String id;
  String title;
  bool isDone;
  DateTime? dueDateTime;

  ToDo({
    required this.id,
    required this.title,
    this.isDone = false,
    this.dueDateTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone ? 1 : 0,
      'dueDateTime': dueDateTime?.millisecondsSinceEpoch,
    };
  }

  factory ToDo.fromMap(Map<String, dynamic> map) {
    return ToDo(
      id: map['id'],
      title: map['title'],
      isDone: map['isDone'] == 1,
      dueDateTime: map['dueDateTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dueDateTime'])
          : null,
    );
  }
}
