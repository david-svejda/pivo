import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/consumption.dart';
import '../providers/auth_provider.dart';
import 'api_provider.dart';

final consumptionProvider =
    AsyncNotifierProvider<UserConsumptionNotifier, List<ConsumptionRecord>>(
        UserConsumptionNotifier.new);

class UserConsumptionNotifier
    extends AsyncNotifier<List<ConsumptionRecord>> {
  @override
  Future<List<ConsumptionRecord>> build() {
    final user = ref.watch(currentUserProvider);
    if (user == null) return Future.value([]);
    return ref.read(apiServiceProvider).getConsumptionByUser(user.id);
  }

  Future<void> record(int beverageId, double quantity) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final r = await ref.read(apiServiceProvider).recordConsumption(
          userId: user.id,
          beverageId: beverageId,
          quantity: quantity,
        );
    final current = state.value ?? [];
    state = AsyncData([r, ...current]);
  }

  Future<void> refresh() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(apiServiceProvider).getConsumptionByUser(user.id));
  }
}

final reportProvider =
    AsyncNotifierProvider<ReportNotifier, List<ReportEntry>>(
        ReportNotifier.new);

class ReportNotifier extends AsyncNotifier<List<ReportEntry>> {
  @override
  Future<List<ReportEntry>> build() =>
      ref.read(apiServiceProvider).getReport();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(apiServiceProvider).getReport());
  }
}

final allConsumptionProvider =
    AsyncNotifierProvider<AllConsumptionNotifier, List<ConsumptionRecord>>(
        AllConsumptionNotifier.new);

class AllConsumptionNotifier
    extends AsyncNotifier<List<ConsumptionRecord>> {
  @override
  Future<List<ConsumptionRecord>> build() =>
      ref.read(apiServiceProvider).getAllConsumption();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(apiServiceProvider).getAllConsumption());
  }
}
