import 'package:sqlite3/sqlite3.dart';

class Beverage {
  final int id;
  final String name;
  final double amountInStock;
  final double pricePerUnit;
  final String unit;

  const Beverage({
    required this.id,
    required this.name,
    required this.amountInStock,
    required this.pricePerUnit,
    required this.unit,
  });

  factory Beverage.fromRow(Row row) => Beverage(
        id: row['id'] as int,
        name: row['name'] as String,
        amountInStock: (row['amount_in_stock'] as num).toDouble(),
        pricePerUnit: (row['price_per_unit'] as num).toDouble(),
        unit: row['unit'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amountInStock': amountInStock,
        'pricePerUnit': pricePerUnit,
        'unit': unit,
      };
}
