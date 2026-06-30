import 'package:sqlite3/sqlite3.dart';

class Beverage {
  final int id;
  final String name;
  final double amountInStock;
  final double pricePerUnit;
  final String unit;
  final bool countsTowardTarget;

  const Beverage({
    required this.id,
    required this.name,
    required this.amountInStock,
    required this.pricePerUnit,
    required this.unit,
    required this.countsTowardTarget,
  });

  factory Beverage.fromRow(Row row) => Beverage(
        id: row['id'] as int,
        name: row['name'] as String,
        amountInStock: (row['amount_in_stock'] as num).toDouble(),
        pricePerUnit: (row['price_per_unit'] as num).toDouble(),
        unit: row['unit'] as String,
        countsTowardTarget: (row['counts_toward_target'] as int) != 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amountInStock': amountInStock,
        'pricePerUnit': pricePerUnit,
        'unit': unit,
        'countsTowardTarget': countsTowardTarget,
      };
}
