import 'package:sqlite3/sqlite3.dart';

class ConsumptionRecord {
  final int id;
  final String userName;
  final String beverageName;
  final String beverageUnit;
  final double quantity;
  final double pricePerUnit;
  final String timestamp;

  const ConsumptionRecord({
    required this.id,
    required this.userName,
    required this.beverageName,
    required this.beverageUnit,
    required this.quantity,
    required this.pricePerUnit,
    required this.timestamp,
  });

  factory ConsumptionRecord.fromRow(Row row) => ConsumptionRecord(
        id: row['id'] as int,
        userName: row['user_name'] as String,
        beverageName: row['beverage_name'] as String,
        beverageUnit: row['unit'] as String,
        quantity: (row['quantity'] as num).toDouble(),
        pricePerUnit: (row['price_per_unit'] as num).toDouble(),
        timestamp: row['timestamp'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userName': userName,
        'beverageName': beverageName,
        'beverageUnit': beverageUnit,
        'quantity': quantity,
        'pricePerUnit': pricePerUnit,
        'totalCost': quantity * pricePerUnit,
        'timestamp': timestamp,
      };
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

  factory ReportEntry.fromRow(Row row) => ReportEntry(
        userName: row['user_name'] as String,
        beverageName: row['beverage_name'] as String,
        totalQuantity: (row['total_quantity'] as num).toDouble(),
        totalCost: (row['total_cost'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'userName': userName,
        'beverageName': beverageName,
        'totalQuantity': totalQuantity,
        'totalCost': totalCost,
      };
}
