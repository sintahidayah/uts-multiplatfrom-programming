import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../models/category.dart';
import '../database/database_helper.dart';

class TodoFormScreen extends StatefulWidget {
  final Todo? todo;
  const TodoFormScreen({super.key, this.todo});

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  DateTime? _selectedDeadline;
  int? _selectedCategoryId;
  List<Category> _categories = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.todo != null) {
      _titleController.text = widget.todo!.title;
      _descController.text = widget.todo!.description;
      if (widget.todo!.deadline != null) {
        _selectedDeadline = DateTime.tryParse(widget.todo!.deadline!);
      }
    }
  }

  Future<void> _loadCategories() async {
    final data = await _dbHelper.getAllCategories();
    setState(() => _categories = data);
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      // SETSTATE: Wajib agar teks di layar berubah setelah pilih tanggal
      setState(() {
        _selectedDeadline = picked;
      });
    }
  }

  Future<void> _saveTodo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final todo = Todo(
      id: widget.todo?.id,
      title: _titleController.text,
      description: _descController.text,
      isDone: widget.todo?.isDone ?? false,
      deadline: _selectedDeadline?.toIso8601String().split('T')[0],
      createdAt: widget.todo?.createdAt ?? DateTime.now().toIso8601String(),
    );

    if (widget.todo == null) {
      await _dbHelper.insertTodo(todo);
    } else {
      await _dbHelper.updateTodo(todo);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.todo == null ? 'Tambah Tugas' : 'Edit Tugas'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Judul tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map(
                    (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedCategoryId = v),
            ),
            const SizedBox(height: 16),
            // Tampilan Deadline
            InkWell(
              onTap: _pickDeadline,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Batas Waktu (Deadline)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _selectedDeadline == null
                      ? 'Pilih tanggal deadline'
                      : '${_selectedDeadline!.day}/${_selectedDeadline!.month}/${_selectedDeadline!.year}',
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _saveTodo,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: _isSaving
                  ? const CircularProgressIndicator()
                  : const Text('SIMPAN TUGAS'),
            ),
          ],
        ),
      ),
    );
  }
}
