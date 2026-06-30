class DrinkingSettings {
  final double drinkingTarget;
  final double totalConsumed;

  const DrinkingSettings({
    required this.drinkingTarget,
    required this.totalConsumed,
  });

  factory DrinkingSettings.fromJson(Map<String, dynamic> json) =>
      DrinkingSettings(
        drinkingTarget: (json['drinkingTarget'] as num).toDouble(),
        totalConsumed: (json['totalConsumed'] as num).toDouble(),
      );

  double get progress =>
      drinkingTarget <= 0 ? 0 : (totalConsumed / drinkingTarget).clamp(0.0, 1.0);
}
