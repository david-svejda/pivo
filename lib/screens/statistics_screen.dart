import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/app_stats.dart';
import '../providers/stats_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiky'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(statsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Chyba: $e')),
        data: (stats) => stats.totalQuantity == 0
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sports_bar, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('Zatím nic nezaznamenáno'),
                  ],
                ),
              )
            : _StatsBody(stats: stats),
      ),
    );
  }
}

class _StatsBody extends StatelessWidget {
  final AppStats stats;
  const _StatsBody({required this.stats});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SummarySection(stats: stats),
        const SizedBox(height: 24),
        _PieSection(stats: stats),
      ],
    );
  }
}

// ── Summary cards ─────────────────────────────────────────────────────────────

class _SummarySection extends StatelessWidget {
  final AppStats stats;
  const _SummarySection({required this.stats});

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Celkový přehled',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.payments_outlined,
                label: 'Celková útrata',
                value: '${stats.totalCost.toStringAsFixed(0)} Kč',
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                icon: Icons.local_bar,
                label: 'Celkem nápojů',
                value: _fmt(stats.totalQuantity),
                color: Theme.of(context).colorScheme.secondaryContainer,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                icon: Icons.emoji_events_outlined,
                label: 'V soutěži',
                value: _fmt(stats.targetQuantity),
                color: Theme.of(context).colorScheme.tertiaryContainer,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          children: [
            Icon(icon, size: 28),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Pie chart ─────────────────────────────────────────────────────────────────

const _kColors = [
  Color(0xFF4E79A7),
  Color(0xFFF28E2B),
  Color(0xFFE15759),
  Color(0xFF76B7B2),
  Color(0xFF59A14F),
  Color(0xFFEDC948),
  Color(0xFFB07AA1),
  Color(0xFFFF9DA7),
  Color(0xFF9C755F),
  Color(0xFFBAB0AC),
];

class _PieSection extends StatefulWidget {
  final AppStats stats;
  const _PieSection({required this.stats});

  @override
  State<_PieSection> createState() => _PieSectionState();
}

class _PieSectionState extends State<_PieSection> {
  int _touched = -1;

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final beverages = widget.stats.byBeverage;

    final sections = List.generate(beverages.length, (i) {
      final bev = beverages[i];
      final isTouched = i == _touched;
      final pct = bev.totalQuantity / widget.stats.totalQuantity * 100;
      return PieChartSectionData(
        value: bev.totalQuantity,
        color: _kColors[i % _kColors.length],
        radius: isTouched ? 90 : 75,
        title: isTouched ? '${_fmt(bev.totalQuantity)}\n(${pct.toStringAsFixed(1)} %)' : '',
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        titlePositionPercentageOffset: 0.6,
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Spotřeba podle nápoje',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 36,
              sectionsSpace: 2,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response == null ||
                        response.touchedSection == null) {
                      _touched = -1;
                    } else {
                      _touched =
                          response.touchedSection!.touchedSectionIndex;
                    }
                  });
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _Legend(beverages: beverages),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final List<BeverageStat> beverages;
  const _Legend({required this.beverages});

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(beverages.length, (i) {
        final bev = beverages[i];
        final color = _kColors[i % _kColors.length];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  bev.name,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                _fmt(bev.totalQuantity),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (!bev.countsTowardTarget)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(Icons.remove_circle_outline,
                      size: 14,
                      color: Theme.of(context).colorScheme.outline),
                ),
            ],
          ),
        );
      }),
    );
  }
}
