import 'package:sqlite3/sqlite3.dart';

class User {
  final int id;
  final String name;
  final bool isAdmin;

  const User({required this.id, required this.name, required this.isAdmin});

  factory User.fromRow(Row row) => User(
        id: row['id'] as int,
        name: row['name'] as String,
        isAdmin: (row['is_admin'] as int) == 1,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isAdmin': isAdmin,
      };
}
