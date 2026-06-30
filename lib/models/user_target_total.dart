class UserTargetTotal {
  final int userId;
  final String userName;
  final double total;

  const UserTargetTotal({
    required this.userId,
    required this.userName,
    required this.total,
  });

  factory UserTargetTotal.fromJson(Map<String, dynamic> json) =>
      UserTargetTotal(
        userId: json['userId'] as int,
        userName: json['userName'] as String,
        total: (json['total'] as num).toDouble(),
      );
}
