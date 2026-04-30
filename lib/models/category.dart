class Category {
  final int? id;
  final String name;

  Category({this.id, required this.name});

  // Konversi dari Object ke Map
  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name};
  }

  // Konversi dari Map ke Object
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(id: map['id'], name: map['name']);
  }
}
