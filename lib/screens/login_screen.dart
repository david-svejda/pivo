import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/users_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/user_target_totals_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userTargetTotalsProvider.notifier).refresh();
      ref.read(settingsProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersProvider);
    final totalsAsync = ref.watch(userTargetTotalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kdo jsi?'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Obnovit',
            onPressed: () {
              ref.read(usersProvider.notifier).refresh();
              ref.read(userTargetTotalsProvider.notifier).refresh();
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Nastavení serveru',
            onPressed: () => context.go('/setup'),
          ),
        ],
      ),
      body: usersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Nelze se připojit k serveru',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('$err',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  ref.read(usersProvider.notifier).refresh();
                  ref.read(userTargetTotalsProvider.notifier).refresh();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Zkusit znovu'),
              ),
            ],
          ),
        ),
        data: (users) {
          if (users.isEmpty) {
            return _EmptyState(onRefresh: () {
              ref.read(usersProvider.notifier).refresh();
              ref.read(userTargetTotalsProvider.notifier).refresh();
            });
          }
          final totals = totalsAsync.asData?.value ?? [];
          final totalMap = {for (final t in totals) t.userId: t.total};
          final sorted = [...users]..sort((a, b) {
              final ta = totalMap[a.id] ?? 0;
              final tb = totalMap[b.id] ?? 0;
              if (tb != ta) return tb.compareTo(ta);
              return a.name.compareTo(b.name);
            });
          return Column(
            children: [
              const _DrinkingProgressBar(),
              Expanded(child: _UserList(users: sorted, totals: totalMap)),
            ],
          );
        },
      ),
    );
  }
}

class _DrinkingProgressBar extends ConsumerWidget {
  const _DrinkingProgressBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    return settingsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (settings) {
        if (settings.drinkingTarget <= 0) return const SizedBox.shrink();
        final pct = (settings.progress * 100).toStringAsFixed(1);
        final consumed = _fmt(settings.totalConsumed);
        final target = _fmt(settings.drinkingTarget);
        return InkWell(
          onTap: () => context.push('/stats'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Společný cíl: $consumed / $target',
                        style: Theme.of(context).textTheme.bodyMedium),
                    Row(
                      children: [
                        Text('$pct %',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right,
                            size: 18,
                            color: Theme.of(context).colorScheme.outline),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: settings.progress,
                    minHeight: 30,
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        );
      },
    );
  }

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
}

class _UserList extends ConsumerWidget {
  final List<User> users;
  final Map<int, double> totals;
  const _UserList({required this.users, required this.totals});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final user = users[i];
        return _UserButton(
          user: user,
          targetTotal: totals[user.id] ?? 0,
          rank: i + 1,
          onTap: () {
            ref.read(currentUserProvider.notifier).setUser(user);
            context.go('/beverages');
          },
        );
      },
    );
  }
}

class _UserButton extends StatelessWidget {
  final User user;
  final double targetTotal;
  final int rank;
  final VoidCallback onTap;
  const _UserButton({
    required this.user,
    required this.targetTotal,
    required this.rank,
    required this.onTap,
  });

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '$rank.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.outline,
                      ),
                ),
              ),
              CircleAvatar(
                radius: 22,
                backgroundColor: user.isAdmin
                    ? colors.primaryContainer
                    : colors.secondaryContainer,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontSize: 18,
                    color: user.isAdmin
                        ? colors.onPrimaryContainer
                        : colors.onSecondaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    if (user.isAdmin)
                      Text('admin',
                          style: TextStyle(
                              fontSize: 11, color: colors.primary)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: targetTotal > 0
                      ? colors.primaryContainer
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _fmt(targetTotal),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: targetTotal > 0
                            ? colors.onPrimaryContainer
                            : colors.outline,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRefresh;
  const _EmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.group_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Žádní uživatelé', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          const Text('Nejprve přidej uživatele přes admin rozhraní.',
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Obnovit'),
          ),
        ],
      ),
    );
  }
}
