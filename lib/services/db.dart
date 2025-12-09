import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:to_do_app/models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if(_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future _init() async {
    String path = join(await getDatabasesPath(), 'todos_database.db'); 
    
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createTable(db, version);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        
      },
    );
  }

  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        completed INTEGER DEFAULT 0,
        deadline INTEGER,
        color TEXT
      )'''
    );
  }


  Future<List<Task>> getTasks() async {
    Database db = await database;
    List maps = await db.query('tasks', orderBy: 'deadline ASC');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  Future<int> insertTask(Task task) async {
    Database db = await database;
    return await db.insert('tasks', task.toMap());
  }

  Future deleteTask(int taskId) async {
    Database db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
  }
}