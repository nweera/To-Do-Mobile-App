import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/todo.dart';

class TodoDatabase {
  static final TodoDatabase instance = TodoDatabase._init();
  static Database? _database;

  TodoDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todo.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        isDone INTEGER NOT NULL,
        dueDateTime INTEGER
      )
    ''');
  }

  // 🔹 CREATE
  Future<void> insertTodo(ToDo todo) async {
    final db = await instance.database;
    await db.insert('todos', todo.toMap());
  }

  // 🔹 READ
  Future<List<ToDo>> getAllTodos() async {
    final db = await instance.database;
    final result = await db.query('todos');
    return result.map((e) => ToDo.fromMap(e)).toList();
  }

  // 🔹 UPDATE
  Future<void> updateTodo(ToDo todo) async {
    final db = await instance.database;
    await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  // 🔹 DELETE
  Future<void> deleteTodo(String id) async {
    final db = await instance.database;
    await db.delete(
      'todos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
