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

class AppStats {
  final double totalCost;
  final double totalQuantity;
  final double targetQuantity;
  final List<BeverageStat> byBeverage;

  const AppStats({
    required this.totalCost,
    required this.totalQuantity,
    required this.targetQuantity,
    required this.byBeverage,
  });

  factory AppStats.fromJson(Map<String, dynamic> json) => AppStats(
        totalCost: (json['totalCost'] as num).toDouble(),
        totalQuantity: (json['totalQuantity'] as num).toDouble(),
        targetQuantity: (json['targetQuantity'] as num).toDouble(),
        byBeverage: (json['byBeverage'] as List)
            .map((e) => BeverageStat.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
