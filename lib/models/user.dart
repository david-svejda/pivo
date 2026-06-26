class User {
  final int id;
  final String name;
  final bool isAdmin;

  const User({required this.id, required this.name, required this.isAdmin});

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        name: json['name'] as String,
        isAdmin: json['isAdmin'] as bool? ?? false,
      );
}
