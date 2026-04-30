class Todo {
  int? id;
  String title;
  String description;
  bool isDone;
  String? deadline;
  String createdAt;
  int? categoryId; // Tambahan untuk relasi kategori

  Todo({
    this.id,
    required this.title,
    required this.description,
    this.isDone = false,
    this.deadline,
    required this.createdAt,
    this.categoryId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isDone': isDone ? 1 : 0,
      'deadline': deadline,
      'createdAt': createdAt,
      'categoryId': categoryId,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isDone: map['isDone'] == 1,
      deadline: map['deadline'],
      createdAt: map['createdAt'],
      categoryId: map['categoryId'],
    );
  }
}
