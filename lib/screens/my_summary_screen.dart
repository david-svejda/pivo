import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/consumption.dart';
import '../providers/auth_provider.dart';
import '../providers/beverages_provider.dart';
import '../providers/consumption_provider.dart';

class MySummaryScreen extends ConsumerWidget {
  const MySummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final recordsAsync = ref.watch(consumptionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Můj účet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Odhlásit',
            onPressed: () {
              ref.read(currentUserProvider.notifier).setUser(null);
              context.go('/login');
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(consumptionProvider.notifier).refresh(),
          ),
        ],
      ),
      body: recordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Chyba: $e')),
        data: (records) {
          if (records.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sentiment_satisfied_alt,
                      size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Zatím nic nezaznamenáno'),
                ],
              ),
            );
          }
          final beverages = ref.watch(beveragesProvider).asData?.value ?? [];
          final countsMap = {
            for (final b in beverages) b.name: b.countsTowardTarget
          };
          return _SummaryList(
            records: records,
            userName: user?.name ?? '',
            countsTowardTarget: countsMap,
          );
        },
      ),
    );
  }
}

class _SummaryList extends StatelessWidget {
  final List<ConsumptionRecord> records;
  final String userName;
  final Map<String, bool> countsTowardTarget;
  const _SummaryList({
    required this.records,
    required this.userName,
    required this.countsTowardTarget,
  });

  Map<String, _BevSummary> _aggregate() {
    final map = <String, _BevSummary>{};
    for (final r in records) {
      map.update(
        r.beverageName,
        (s) => _BevSummary(
          name: s.name,
          unit: s.unit,
          totalQuantity: s.totalQuantity + r.quantity,
          totalCost: s.totalCost + r.totalCost,
          countsTowardTarget: s.countsTowardTarget,
        ),
        ifAbsent: () => _BevSummary(
          name: r.beverageName,
          unit: r.beverageUnit,
          totalQuantity: r.quantity,
          totalCost: r.totalCost,
          countsTowardTarget: countsTowardTarget[r.beverageName] ?? true,
        ),
      );
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final summary = _aggregate();
    final grandTotal = summary.values
        .fold<double>(0, (sum, s) => sum + s.totalCost);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...summary.values.map((s) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: s.countsTowardTarget
                        ? null
                        : Colors.lightBlue.shade50,
                    child: ListTile(
                      leading: const Icon(Icons.sports_bar),
                      title: Text(s.name),
                      subtitle: Text(
                          '${_fmt(s.totalQuantity)} ${s.unit}'),
                      trailing: Text(
                        '${s.totalCost.toStringAsFixed(0)} Kč',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  )),
            ],
          ),
        ),
        Container(
          color: Theme.of(context).colorScheme.primaryContainer,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Celkem k úhradě',
                  style: Theme.of(context).textTheme.titleMedium),
              Text(
                '${grandTotal.toStringAsFixed(0)} Kč',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
}

class _BevSummary {
  final String name;
  final String unit;
  final double totalQuantity;
  final double totalCost;
  final bool countsTowardTarget;
  const _BevSummary({
    required this.name,
    required this.unit,
    required this.totalQuantity,
    required this.totalCost,
    required this.countsTowardTarget,
  });
}
