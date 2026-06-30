import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/beverage.dart';
import '../../providers/auth_provider.dart';
import '../../providers/beverages_provider.dart';

class StockScreen extends ConsumerWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beveragesAsync = ref.watch(beveragesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sklad'),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBeverageDialog(context, ref, null),
        icon: const Icon(Icons.add),
        label: const Text('Přidat nápoj'),
      ),
      body: beveragesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Chyba: $e')),
        data: (beverages) => beverages.isEmpty
            ? const Center(child: Text('Sklad je prázdný'))
            : ListView.separated(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: beverages.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) =>
                    _BeverageTile(beverage: beverages[i]),
              ),
      ),
    );
  }

  void _showBeverageDialog(
      BuildContext context, WidgetRef ref, Beverage? existing) {
    showDialog<void>(
      context: context,
      builder: (_) => _BeverageDialog(existing: existing, ref: ref),
    );
  }
}

class _BeverageTile extends ConsumerWidget {
  final Beverage beverage;
  const _BeverageTile({required this.beverage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: const Icon(Icons.sports_bar),
      title: Text(beverage.name),
      subtitle: Text(
          '${beverage.pricePerUnit.toStringAsFixed(0)} Kč / ${beverage.unit}${beverage.countsTowardTarget ? ' · do cíle' : ''}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chip(
            label: Text(
                '${_fmt(beverage.amountInStock)} ${beverage.unit}'),
            backgroundColor: beverage.amountInStock <= 0
                ? Colors.red.shade100
                : Colors.green.shade100,
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) =>
                  _BeverageDialog(existing: beverage, ref: ref),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Smazat nápoj?'),
        content: Text('Opravdu smazat „${beverage.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Zrušit')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(beveragesProvider.notifier)
                  .remove(beverage.id);
            },
            child: const Text('Smazat'),
          ),
        ],
      ),
    );
  }
}

class _BeverageDialog extends StatefulWidget {
  final Beverage? existing;
  final WidgetRef ref;
  const _BeverageDialog({required this.existing, required this.ref});

  @override
  State<_BeverageDialog> createState() => _BeverageDialogState();
}

class _BeverageDialogState extends State<_BeverageDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _price;
  late final TextEditingController _unit;
  bool _saving = false;
  late bool _countsTowardTarget;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _name = TextEditingController(text: b?.name ?? '');
    _amount = TextEditingController(
        text: b != null ? _fmt(b.amountInStock) : '');
    _price = TextEditingController(
        text: b != null ? b.pricePerUnit.toStringAsFixed(0) : '');
    _unit = TextEditingController(text: b?.unit ?? 'ks');
    _countsTowardTarget = b?.countsTowardTarget ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _price.dispose();
    _unit.dispose();
    super.dispose();
  }

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final notifier = widget.ref.read(beveragesProvider.notifier);
      if (widget.existing == null) {
        await notifier.add(
          name: _name.text.trim(),
          amountInStock: double.parse(_amount.text),
          pricePerUnit: double.parse(_price.text),
          unit: _unit.text.trim(),
          countsTowardTarget: _countsTowardTarget,
        );
      } else {
        await notifier.edit(
          id: widget.existing!.id,
          name: _name.text.trim(),
          amountInStock: double.parse(_amount.text),
          pricePerUnit: double.parse(_price.text),
          unit: _unit.text.trim(),
          countsTowardTarget: _countsTowardTarget,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Chyba: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          widget.existing == null ? 'Nový nápoj' : 'Upravit nápoj'),
      content: SizedBox(
        width: 320,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration:
                    const InputDecoration(labelText: 'Název', border: OutlineInputBorder()),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Povinné' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: const InputDecoration(
                          labelText: 'Množství',
                          border: OutlineInputBorder()),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Povinné';
                        if (double.tryParse(v) == null) return 'Číslo';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _unit,
                      decoration: const InputDecoration(
                          labelText: 'Jednotka',
                          border: OutlineInputBorder()),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Povinné' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Cena (Kč / jednotku)',
                    border: OutlineInputBorder()),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Povinné';
                  if (double.tryParse(v) == null) return 'Číslo';
                  return null;
                },
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Počítá se do cíle'),
                value: _countsTowardTarget,
                onChanged: (v) => setState(() => _countsTowardTarget = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: const Text('Zrušit')),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Uložit'),
        ),
      ],
    );
  }
}
