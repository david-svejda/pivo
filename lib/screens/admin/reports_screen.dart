import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/consumption.dart';
import '../../providers/auth_provider.dart';
import '../../providers/consumption_provider.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(reportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Přehled spotřeby'),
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
            onPressed: () => ref.read(reportProvider.notifier).refresh(),
          ),
        ],
      ),
      body: reportAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Chyba: $e')),
        data: (entries) {
          if (entries.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bar_chart, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Zatím žádná spotřeba'),
                ],
              ),
            );
          }
          return _ReportTable(entries: entries);
        },
      ),
    );
  }
}

class _ReportTable extends StatelessWidget {
  final List<ReportEntry> entries;
  const _ReportTable({required this.entries});

  @override
  Widget build(BuildContext context) {
    // Group by user
    final Map<String, List<ReportEntry>> byUser = {};
    for (final e in entries) {
      (byUser[e.userName] ??= []).add(e);
    }

    final totalByUser = {
      for (final kv in byUser.entries)
        kv.key: kv.value.fold<double>(0, (s, e) => s + e.totalCost)
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final user in byUser.keys) ...[
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      const Icon(Icons.person),
                      const SizedBox(width: 8),
                      Text(user,
                          style:
                              Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      Text(
                        '${totalByUser[user]!.toStringAsFixed(0)} Kč',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary,
                                fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                for (final entry in byUser[user]!)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.sports_bar, size: 20),
                    title: Text(entry.beverageName),
                    trailing: Text(
                        '${_fmt(entry.totalQuantity)} × ${entry.totalCost ~/ entry.totalQuantity} Kč = ${entry.totalCost.toStringAsFixed(0)} Kč'),
                  ),
              ],
            ),
          ),
        ],
        // Grand total
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Celkem: ',
                  style: Theme.of(context).textTheme.titleLarge),
              Text(
                '${totalByUser.values.fold<double>(0, (s, v) => s + v).toStringAsFixed(0)} Kč',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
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
