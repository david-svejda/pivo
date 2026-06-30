class BeverageStat {
  final String name;
  final double totalQuantity;
  final double totalCost;
  final bool countsTowardTarget;

  const BeverageStat({
    required this.name,
    required this.totalQuantity,
    required this.totalCost,
    required this.countsTowardTarget,
  });

  factory BeverageStat.fromJson(Map<String, dynamic> json) => BeverageStat(
        name: json['name'] as String,
        totalQuantity: (json['totalQuantity'] as num).toDouble(),
        totalCost: (json['totalCost'] as num).toDouble(),
        countsTowardTarget: json['countsTowardTarget'] as bool,
      );
}

class Leader {
  final String name;
  final double total;

  const Leader({required this.name, required this.total});

  factory Leader.fromJson(Map<String, dynamic> json) => Leader(
        name: json['name'] as String,
        total: (json['total'] as num).toDouble(),
      );
}

class AppStats {
  final double totalCost;
  final double totalQuantity;
  final double targetQuantity;
  final List<BeverageStat> byBeverage;
  final Leader? overallLeader;
  final Leader? todayLeader;

  const AppStats({
    required this.totalCost,
    required this.totalQuantity,
    required this.targetQuantity,
    required this.byBeverage,
    required this.overallLeader,
    required this.todayLeader,
  });

  factory AppStats.fromJson(Map<String, dynamic> json) => AppStats(
        totalCost: (json['totalCost'] as num).toDouble(),
        totalQuantity: (json['totalQuantity'] as num).toDouble(),
        targetQuantity: (json['targetQuantity'] as num).toDouble(),
        byBeverage: (json['byBeverage'] as List)
            .map((e) => BeverageStat.fromJson(e as Map<String, dynamic>))
            .toList(),
        overallLeader: json['overallLeader'] == null
            ? null
            : Leader.fromJson(json['overallLeader'] as Map<String, dynamic>),
        todayLeader: json['todayLeader'] == null
            ? null
            : Leader.fromJson(json['todayLeader'] as Map<String, dynamic>),
      );
}
