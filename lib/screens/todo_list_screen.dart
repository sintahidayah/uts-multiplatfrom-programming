import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/todo.dart';
import 'todo_form_screen.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _todos = [];
  String _searchQuery = '';
  bool? _filterStatus;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _refreshTodos();
  }

  Future<void> _refreshTodos() async {
    final data = await _dbHelper.getTodosWithCategoryName();
    setState(() {
      _todos = data;
    });
  }

  void _deleteTodo(int id) async {
    await _dbHelper.deleteTodo(id);
    _refreshTodos();
  }

  @override
  Widget build(BuildContext context) {
    final filteredTodos = _todos.where((item) {
      final title = (item['title'] ?? '').toString().toLowerCase();
      final matchesSearch = title.contains(_searchQuery.toLowerCase());
      final bool matchesStatus =
          _filterStatus == null || (item['isDone'] == (_filterStatus! ? 1 : 0));
      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        // Judul berubah menjadi TextField saat _isSearching aktif
        title: _isSearching
            ? TextField(
                autofocus: true,
                // Memberi warna teks hitam agar terlihat jelas (tidak transparan)
                style: const TextStyle(color: Colors.black, fontSize: 18),
                decoration: const InputDecoration(
                  hintText: 'Ketik untuk mencari...',
                  hintStyle: TextStyle(color: Colors.black54),
                  border: InputBorder.none,
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              )
            : const Text('Todo List'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchQuery = '';
              });
            },
          ),
          PopupMenuButton<bool?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (val) => setState(() => _filterStatus = val),
            itemBuilder: (context) => [
              const PopupMenuItem(value: null, child: Text('Semua Tugas')),
              const PopupMenuItem(value: false, child: Text('Belum Selesai')),
              const PopupMenuItem(value: true, child: Text('Selesai')),
            ],
          ),
        ],
      ),
      body: filteredTodos.isEmpty
          ? const Center(child: Text('Tugas tidak ditemukan.'))
          : ListView.builder(
              itemCount: filteredTodos.length,
              itemBuilder: (context, index) {
                final item = filteredTodos[index];
                final todo = Todo.fromMap(item);
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.isDone,
                      onChanged: (val) async {
                        todo.isDone = val!;
                        await _dbHelper.updateTodo(todo);
                        _refreshTodos();
                      },
                    ),
                    title: Text(
                      todo.title,
                      style: TextStyle(
                        decoration: todo.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      'Kategori: ${item['categoryName'] ?? 'Umum'}\nDeadline: ${item['deadline'] ?? '-'}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteTodo(todo.id!),
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TodoFormScreen(todo: todo),
                        ),
                      );
                      _refreshTodos();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TodoFormScreen()),
          );
          _refreshTodos();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
