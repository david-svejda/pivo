class ConsumptionRecord {
  final int id;
  final String userName;
  final String beverageName;
  final String beverageUnit;
  final double quantity;
  final double pricePerUnit;
  final double totalCost;
  final DateTime timestamp;

  const ConsumptionRecord({
    required this.id,
    required this.userName,
    required this.beverageName,
    required this.beverageUnit,
    required this.quantity,
    required this.pricePerUnit,
    required this.totalCost,
    required this.timestamp,
  });

  factory ConsumptionRecord.fromJson(Map<String, dynamic> json) =>
      ConsumptionRecord(
        id: json['id'] as int,
        userName: json['userName'] as String,
        beverageName: json['beverageName'] as String,
        beverageUnit: json['beverageUnit'] as String? ?? 'ks',
        quantity: (json['quantity'] as num).toDouble(),
        pricePerUnit: (json['pricePerUnit'] as num).toDouble(),
        totalCost: (json['totalCost'] as num).toDouble(),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class ReportEntry {
  final String userName;
  final String beverageName;
  final double totalQuantity;
  final double totalCost;

  const ReportEntry({
    required this.userName,
    required this.beverageName,
    required this.totalQuantity,
    required this.totalCost,
  });

  factory ReportEntry.fromJson(Map<String, dynamic> json) => ReportEntry(
        userName: json['userName'] as String,
        beverageName: json['beverageName'] as String,
        totalQuantity: (json['totalQuantity'] as num).toDouble(),
        totalCost: (json['totalCost'] as num).toDouble(),
      );
}
