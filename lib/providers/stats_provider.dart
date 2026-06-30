import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_stats.dart';
import 'api_provider.dart';

final statsProvider =
    AsyncNotifierProvider<StatsNotifier, AppStats>(StatsNotifier.new);

class StatsNotifier extends AsyncNotifier<AppStats> {
  @override
  Future<AppStats> build() => ref.read(apiServiceProvider).getStats();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state =
        await AsyncValue.guard(() => ref.read(apiServiceProvider).getStats());
  }
}
