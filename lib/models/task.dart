import 'dart:convert';

class Task {
  final int? id;
  final String title;
  final bool done;

  Task({this.id, required this.title, this.done = false});

  Task copyWith({int? id, String? title, bool? done}) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'done': done ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] == null ? null : (map['id'] is int ? map['id'] as int : int.tryParse(map['id'].toString())),
      title: map['title'] ?? '',
      done: (map['done'] == 1 || map['done'] == true || map['done'] == '1'),
    );
  }

  String toJson() => json.encode({'id': id, 'title': title, 'done': done});

  factory Task.fromJson(String source) {
    final map = json.decode(source) as Map<String, dynamic>;
    return Task.fromMap(map);
  }

  @override
  String toString() => 'Task(id: \$id, title: \$title, done: \$done)';
}
