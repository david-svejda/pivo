import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/beverage.dart';
import '../providers/auth_provider.dart';
import '../providers/beverages_provider.dart';
import '../providers/consumption_provider.dart';

class BeverageScreen extends ConsumerWidget {
  const BeverageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final beveragesAsync = ref.watch(beveragesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ahoj, ${_vocative(user?.name ?? '')}!'),
            Text('Vyber si pivo 🍺',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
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
            onPressed: () => ref.read(beveragesProvider.notifier).refresh(),
          ),
        ],
      ),
      body: beveragesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('$err', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    ref.read(beveragesProvider.notifier).refresh(),
                child: const Text('Zkusit znovu'),
              ),
            ],
          ),
        ),
        data: (beverages) => beverages.isEmpty
            ? const Center(child: Text('Žádné nápoje v nabídce'))
            : _BeverageGrid(beverages: beverages),
      ),
    );
  }
}

class _BeverageGrid extends StatelessWidget {
  final List<Beverage> beverages;
  const _BeverageGrid({required this.beverages});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.9,
        ),
        itemCount: beverages.length,
        itemBuilder: (context, i) => _BeverageCard(beverage: beverages[i]),
      ),
    );
  }
}

class _BeverageCard extends ConsumerWidget {
  final Beverage beverage;
  const _BeverageCard({required this.beverage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outOfStock = beverage.amountInStock <= 0;
    final colors = Theme.of(context).colorScheme;

    Color? cardColor;
    if (outOfStock) {
      cardColor = colors.surfaceContainerHighest;
    } else if (!beverage.countsTowardTarget) {
      cardColor = Colors.lightBlue.shade50;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      color: cardColor,
      child: InkWell(
        onTap: outOfStock
            ? null
            : () => _showConsumeDialog(context, ref, beverage),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.sports_bar,
                size: 40,
                color: outOfStock ? colors.outline : colors.primary,
              ),
              const SizedBox(height: 8),
              Text(
                beverage.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: outOfStock ? colors.outline : null,
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${beverage.pricePerUnit.toStringAsFixed(0)} Kč / ${beverage.unit}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              _StockChip(beverage: beverage),
            ],
          ),
        ),
      ),
    );
  }

  void _showConsumeDialog(
      BuildContext context, WidgetRef ref, Beverage bev) {
    showDialog<void>(
      context: context,
      builder: (_) => _ConsumeDialog(beverage: bev, ref: ref),
    );
  }
}

class _StockChip extends StatelessWidget {
  final Beverage beverage;
  const _StockChip({required this.beverage});

  @override
  Widget build(BuildContext context) {
    final outOfStock = beverage.amountInStock <= 0;
    return Chip(
      padding: EdgeInsets.zero,
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      label: Text(
        outOfStock
            ? 'Vyprodáno'
            : 'Zbývá: ${beverage.amountInStock % 1 == 0 ? beverage.amountInStock.toInt() : beverage.amountInStock} ${beverage.unit}',
        style: const TextStyle(fontSize: 11),
      ),
      backgroundColor: outOfStock ? Colors.red.shade100 : Colors.green.shade100,
    );
  }
}

class _ConsumeDialog extends StatefulWidget {
  final Beverage beverage;
  final WidgetRef ref;
  const _ConsumeDialog({required this.beverage, required this.ref});

  @override
  State<_ConsumeDialog> createState() => _ConsumeDialogState();
}

class _ConsumeDialogState extends State<_ConsumeDialog> {
  int _quantity = 1;
  bool _loading = false;

  int get _maxQty =>
      widget.beverage.amountInStock.floor().clamp(1, 20);

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      await widget.ref
          .read(consumptionProvider.notifier)
          .record(widget.beverage.id, _quantity.toDouble());
      await widget.ref.read(beveragesProvider.notifier).refresh();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Chyba: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCost =
        (_quantity * widget.beverage.pricePerUnit).toStringAsFixed(0);
    return AlertDialog(
      title: Text(widget.beverage.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
              'Cena: ${widget.beverage.pricePerUnit.toStringAsFixed(0)} Kč / ${widget.beverage.unit}'),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filled(
                icon: const Icon(Icons.remove),
                onPressed:
                    _quantity > 1 ? () => setState(() => _quantity--) : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  '$_quantity',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton.filled(
                icon: const Icon(Icons.add),
                onPressed: _quantity < _maxQty
                    ? () => setState(() => _quantity++)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Celkem: $totalCost Kč',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: const Text('Zrušit'),
        ),
        FilledButton(
          onPressed: _loading ? null : _confirm,
          child: _loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Potvrdit'),
        ),
      ],
    );
  }
}

String _vocative(String name) {
  if (name.isEmpty) return name;
  final lower = name.toLowerCase();

  // Already ends in a vowel that doesn't change in vocative.
  if (lower.endsWith('e') || lower.endsWith('é') ||
      lower.endsWith('í') || lower.endsWith('ý') ||
      lower.endsWith('o') || lower.endsWith('ó') ||
      lower.endsWith('u') || lower.endsWith('ů') || lower.endsWith('ú')) {
    return name;
  }

  // -a / -á → -o  (Jana→Jano, Honza→Honzo, Sára→Sáro)
  if (lower.endsWith('a') || lower.endsWith('á')) {
    return '${name.substring(0, name.length - 1)}o';
  }

  // -el after consonant: mobile e  (Pavel→Pavle, Karel→Karle)
  // When preceded by a vowel (Daniel) the e is not mobile → falls to default.
  if (lower.endsWith('el') && name.length >= 3) {
    const vowels = 'aeiouyáéíóúůýě';
    if (!vowels.contains(lower[lower.length - 3])) {
      return '${name.substring(0, name.length - 2)}le';
    }
  }

  // -ek → -ku  (Radek→Radku, Marek→Marku)
  if (lower.endsWith('ek')) {
    return '${name.substring(0, name.length - 2)}ku';
  }

  // -j → -ji  (Ondřej→Ondřeji)
  if (lower.endsWith('j')) {
    return '${name}i';
  }

  // soft sibilants → -i  (Tomáš→Tomáši, Aleš→Aleši, Luboš→Luboši)
  if (lower.endsWith('š') || lower.endsWith('č') ||
      lower.endsWith('ž') || lower.endsWith('ř') ||
      lower.endsWith('c')) {
    return '${name}i';
  }

  // -k → -ku  (Patrik→Patriku, Dominik→Dominiku)
  if (lower.endsWith('k')) {
    return '${name}u';
  }

  // default: add -e  (Martin→Martine, Adam→Adame, Jakub→Jakube, Michal→Michale)
  return '${name}e';
}
