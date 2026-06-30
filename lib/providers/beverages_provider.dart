import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/beverage.dart';
import 'api_provider.dart';

final beveragesProvider =
    AsyncNotifierProvider<BeveragesNotifier, List<Beverage>>(
        BeveragesNotifier.new);

class BeveragesNotifier extends AsyncNotifier<List<Beverage>> {
  @override
  Future<List<Beverage>> build() =>
      ref.read(apiServiceProvider).getBeverages();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(apiServiceProvider).getBeverages());
  }

  Future<void> add({
    required String name,
    required double amountInStock,
    required double pricePerUnit,
    required String unit,
    required bool countsTowardTarget,
  }) async {
    final bev = await ref.read(apiServiceProvider).createBeverage(
          name: name,
          amountInStock: amountInStock,
          pricePerUnit: pricePerUnit,
          unit: unit,
          countsTowardTarget: countsTowardTarget,
        );
    final current = state.value ?? [];
    state = AsyncData([...current, bev]);
  }

  Future<void> edit({
    required int id,
    required String name,
    required double amountInStock,
    required double pricePerUnit,
    required String unit,
    required bool countsTowardTarget,
  }) async {
    final updated = await ref.read(apiServiceProvider).updateBeverage(
          id: id,
          name: name,
          amountInStock: amountInStock,
          pricePerUnit: pricePerUnit,
          unit: unit,
          countsTowardTarget: countsTowardTarget,
        );
    final current = state.value ?? [];
    state = AsyncData(current.map((b) => b.id == id ? updated : b).toList());
  }

  Future<void> remove(int id) async {
    await ref.read(apiServiceProvider).deleteBeverage(id);
    final current = state.value ?? [];
    state = AsyncData(current.where((b) => b.id != id).toList());
  }
}
