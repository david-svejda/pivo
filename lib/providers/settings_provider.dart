import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/drinking_settings.dart';
import 'api_provider.dart';

final settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, DrinkingSettings>(
        SettingsNotifier.new);

class SettingsNotifier extends AsyncNotifier<DrinkingSettings> {
  @override
  Future<DrinkingSettings> build() =>
      ref.read(apiServiceProvider).getSettings();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(apiServiceProvider).getSettings());
  }

  Future<void> setTarget(double target) async {
    final updated =
        await ref.read(apiServiceProvider).updateDrinkingTarget(target);
    state = AsyncData(updated);
  }
}
