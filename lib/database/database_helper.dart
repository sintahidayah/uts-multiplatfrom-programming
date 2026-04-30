import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo.dart';
import '../models/category.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todo_app.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    // Buat tabel kategori dulu
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    // Buat tabel todos (Hanya SATU KALI dengan struktur lengkap)
    await db.execute('''
      CREATE TABLE todos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        isDone INTEGER NOT NULL DEFAULT 0,
        deadline TEXT,
        createdAt TEXT NOT NULL,
        categoryId INTEGER, 
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
      )
    ''');

    // Seed data kategori agar tidak kosong saat pertama run
    await db.execute(
      "INSERT INTO categories (name) VALUES ('Kuliah'), ('Kerja'), ('Pribadi')",
    );
  }

  Future<int> insertTodo(Todo todo) async {
    final db = await database;
    return await db.insert('todos', todo.toMap());
  }

  // Mengambil data lengkap dengan Nama Kategori untuk UI
  Future<List<Map<String, dynamic>>> getTodosWithCategoryName() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT todos.*, categories.name as categoryName 
      FROM todos 
      LEFT JOIN categories ON todos.categoryId = categories.id
      ORDER BY todos.id DESC
    ''');
  }

  Future<int> updateTodo(Todo todo) async {
    final db = await database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  Future<int> deleteTodo(int id) async {
    final db = await database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  // Fitur Searching (Soal 4)
  Future<List<Todo>> searchTodos(String keyword) async {
    final db = await database;
    final maps = await db.query(
      'todos',
      where: 'title LIKE ?',
      whereArgs: ['%$keyword%'],
    );
    return List.generate(maps.length, (i) => Todo.fromMap(maps[i]));
  }

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return maps.map((e) => Category.fromMap(e)).toList();
  }
}
