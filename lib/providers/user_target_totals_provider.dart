import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_target_total.dart';
import 'api_provider.dart';

final userTargetTotalsProvider =
    AsyncNotifierProvider<UserTargetTotalsNotifier, List<UserTargetTotal>>(
        UserTargetTotalsNotifier.new);

class UserTargetTotalsNotifier extends AsyncNotifier<List<UserTargetTotal>> {
  @override
  Future<List<UserTargetTotal>> build() =>
      ref.read(apiServiceProvider).getUserTargetTotals();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(apiServiceProvider).getUserTargetTotals());
  }
}
