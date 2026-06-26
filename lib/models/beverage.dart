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

  factory Beverage.fromJson(Map<String, dynamic> json) => Beverage(
        id: json['id'] as int,
        name: json['name'] as String,
        amountInStock: (json['amountInStock'] as num).toDouble(),
        pricePerUnit: (json['pricePerUnit'] as num).toDouble(),
        unit: json['unit'] as String? ?? 'ks',
      );

  Beverage copyWith({
    String? name,
    double? amountInStock,
    double? pricePerUnit,
    String? unit,
  }) =>
      Beverage(
        id: id,
        name: name ?? this.name,
        amountInStock: amountInStock ?? this.amountInStock,
        pricePerUnit: pricePerUnit ?? this.pricePerUnit,
        unit: unit ?? this.unit,
      );
}
